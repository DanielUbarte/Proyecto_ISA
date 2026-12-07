import '../database/query_executor.dart';
import '../models/api_models.dart';

/// Repositorio SQL parametrizado para `academic_evaluations` y `evaluation_results`.
class EvaluationRepository {
  final DbExecutor _db;

  EvaluationRepository(this._db);

  static const String _selectResultsJoined = '''
SELECT er.result_id, er.evaluation_id, er.student_id, er.teacher_id,
       er.score, er.observations, er.evaluated_at,
       ae.section_id, ae.activity_title,
       ms.module_id, ms.title AS section_title,
       m.title AS module_title,
       su.full_name AS student_name,
       sp.grade AS student_grade,
       tu.full_name AS teacher_name
FROM evaluation_results er
INNER JOIN academic_evaluations ae ON ae.evaluation_id = er.evaluation_id
INNER JOIN module_sections ms ON ms.section_id = ae.section_id
INNER JOIN modules m ON m.module_id = ms.module_id
INNER JOIN users su ON su.user_id = er.student_id
INNER JOIN student_profiles sp ON sp.student_id = er.student_id
INNER JOIN users tu ON tu.user_id = er.teacher_id
''';

  Future<List<Map<String, dynamic>>> listAcademicEvaluations({
    String? moduleId,
  }) async {
    final rows = await _db.query(
      '''
      SELECT ae.evaluation_id, ae.section_id, ae.teacher_id, ae.activity_title,
             ae.max_score, ae.passing_score, ae.created_at,
             ms.module_id, ms.title AS section_title,
             m.title AS module_title,
             u.full_name AS teacher_name
      FROM academic_evaluations ae
      INNER JOIN module_sections ms ON ms.section_id = ae.section_id
      INNER JOIN modules m ON m.module_id = ms.module_id
      INNER JOIN users u ON u.user_id = ae.teacher_id
      WHERE (@moduleId::text IS NULL OR ms.module_id = @moduleId)
      ORDER BY ae.created_at DESC
      ''',
      parameters: {'moduleId': moduleId},
    );
    return rows.map((r) => {
      'id': r.columns['evaluation_id'],
      'sectionId': r.columns['section_id'],
      'teacherId': r.columns['teacher_id'],
      'teacherName': r.columns['teacher_name'],
      'moduleId': r.columns['module_id'],
      'moduleTitle': r.columns['module_title'],
      'sectionTitle': r.columns['section_title'],
      'activityTitle': r.columns['activity_title'],
      'maxScore': parsePgDouble(r.columns['max_score'], 100.0),
      'passingScore': parsePgDouble(r.columns['passing_score'], 71.0),
      'createdAt': parsePgIsoDate(r.columns['created_at']),
    }).toList(growable: false);
  }

  Future<List<EvaluationResultDto>> listResults({
    String? studentId,
    String? moduleId,
    String? sectionTitle,
    String? grade,
    String? teacherId,
  }) async {
    final rows = await _db.query(
      '''
      $_selectResultsJoined
      WHERE (@studentId::text IS NULL OR er.student_id = @studentId)
        AND (@moduleId::text IS NULL OR ms.module_id = @moduleId)
        AND (@sectionTitle::text IS NULL OR LOWER(TRIM(ms.title)) = LOWER(TRIM(@sectionTitle)))
        AND (@grade::text IS NULL OR sp.grade = @grade)
        AND (@teacherId::text IS NULL OR er.teacher_id = @teacherId)
      ORDER BY er.evaluated_at DESC
      ''',
      parameters: {
        'studentId': studentId,
        'moduleId': moduleId,
        'sectionTitle': sectionTitle,
        'grade': grade,
        'teacherId': teacherId,
      },
    );
    return rows
        .map((r) => EvaluationResultDto.fromRow(r.columns))
        .toList(growable: false);
  }

  Future<EvaluationResultDto?> findResultById(String resultId) async {
    final rows = await _db.query(
      '$_selectResultsJoined WHERE er.result_id = @resultId LIMIT 1',
      parameters: {'resultId': resultId},
    );
    if (rows.isEmpty) return null;
    return EvaluationResultDto.fromRow(rows.first.columns);
  }

  /// Inserta o actualiza la calificación de un estudiante respetando la normalización
  /// 3FN entre `academic_evaluations` y `evaluation_results`.
  Future<EvaluationResultDto> upsertEvaluationResult({
    required String evaluationId,
    required String resultId,
    required String sectionId,
    required String teacherId,
    required String studentId,
    required String activityTitle,
    required double score,
    required String observations,
  }) async {
    final resolvedResultId = await _db.runInTransaction((tx) async {
      final existingEval = await tx.query(
        '''
        SELECT evaluation_id
        FROM academic_evaluations
        WHERE section_id = @sectionId
          AND LOWER(TRIM(activity_title)) = LOWER(TRIM(@activityTitle))
        LIMIT 1
        ''',
        parameters: {
          'sectionId': sectionId,
          'activityTitle': activityTitle,
        },
      );

      final String targetEvalId;
      if (existingEval.isNotEmpty) {
        targetEvalId = existingEval.first.columns['evaluation_id'] as String;
      } else {
        targetEvalId = evaluationId;
        await tx.execute(
          '''
          INSERT INTO academic_evaluations (
            evaluation_id, section_id, teacher_id, activity_title
          ) VALUES (
            @evaluationId, @sectionId, @teacherId, @activityTitle
          )
          ''',
          parameters: {
            'evaluationId': targetEvalId,
            'sectionId': sectionId,
            'teacherId': teacherId,
            'activityTitle': activityTitle.trim(),
          },
        );
      }

      final rows = await tx.query(
        '''
        INSERT INTO evaluation_results (
          result_id, evaluation_id, student_id, teacher_id, score, observations
        ) VALUES (
          @resultId, @evaluationId, @studentId, @teacherId, @score, @observations
        )
        ON CONFLICT (evaluation_id, student_id) DO UPDATE SET
          score = EXCLUDED.score,
          observations = EXCLUDED.observations,
          teacher_id = EXCLUDED.teacher_id,
          evaluated_at = CURRENT_TIMESTAMP,
          updated_at = CURRENT_TIMESTAMP
        RETURNING result_id
        ''',
        parameters: {
          'resultId': resultId,
          'evaluationId': targetEvalId,
          'studentId': studentId,
          'teacherId': teacherId,
          'score': score,
          'observations': observations.trim(),
        },
      );

      return rows.first.columns['result_id'] as String;
    });

    return (await findResultById(resolvedResultId))!;
  }

  Future<EvaluationResultDto?> updateResultById({
    required String resultId,
    required String teacherId,
    required double score,
    required String observations,
  }) async {
    final affected = await _db.execute(
      '''
      UPDATE evaluation_results
      SET score = @score,
          observations = @observations,
          teacher_id = @teacherId,
          updated_at = CURRENT_TIMESTAMP
      WHERE result_id = @resultId
      ''',
      parameters: {
        'resultId': resultId,
        'teacherId': teacherId,
        'score': score,
        'observations': observations.trim(),
      },
    );
    if (affected == 0) return null;
    return findResultById(resultId);
  }

  Future<bool> deleteResultById(String resultId) async {
    final affected = await _db.execute(
      'DELETE FROM evaluation_results WHERE result_id = @resultId',
      parameters: {'resultId': resultId},
    );
    return affected > 0;
  }
}
