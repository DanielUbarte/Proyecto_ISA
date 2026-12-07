import 'dart:math';
import '../models/api_models.dart';
import '../models/auth_context.dart';
import '../repositories/document_repository.dart';
import '../repositories/evaluation_repository.dart';
import '../utils/app_exception.dart';
import '../utils/validators.dart';

/// Servicio de negocio para evaluaciones académicas, calificaciones y analíticas reales.
class EvaluationService {
  final EvaluationRepository _evalRepo;
  final DocumentRepository _docRepo;

  EvaluationService(this._evalRepo, this._docRepo);

  Future<List<Map<String, dynamic>>> listAcademicEvaluations({
    String? moduleId,
  }) =>
      _evalRepo.listAcademicEvaluations(moduleId: moduleId);

  Future<List<EvaluationResultDto>> listResults({
    required AuthContext actor,
    String? studentId,
    String? moduleId,
    String? sectionTitle,
    String? grade,
  }) async {
    // Un estudiante solo puede consultar sus propias calificaciones.
    final effectiveStudentId = actor.isTeacher ? studentId : actor.userId;

    return _evalRepo.listResults(
      studentId: effectiveStudentId,
      moduleId: moduleId,
      sectionTitle: sectionTitle,
      grade: grade,
    );
  }

  Future<EvaluationResultDto> saveResult({
    required AuthContext actor,
    required Map<String, dynamic> body,
  }) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Solo los docentes autorizados pueden registrar calificaciones.');
    }

    final studentId = Validators.requireNonEmptyString(body, 'studentId',
        label: 'estudiante', maxLength: 64);
    final moduleId = Validators.optionalString(
      body,
      'moduleId',
      defaultValue: 'mod_contemporanea',
      maxLength: 64,
    );
    final sectionTitle = Validators.optionalString(
      body,
      'sectionTitle',
      defaultValue: '9 de enero de 1964',
      maxLength: 180,
    );
    final activityTitle = Validators.optionalString(
      body,
      'activityTitle',
      defaultValue: 'Comprobación de Lectura',
      maxLength: 220,
    );
    final score = Validators.requireScore(body);
    final observations =
        Validators.optionalString(body, 'observations', maxLength: 2000);

    final sectionId = await _docRepo.ensureSection(
      moduleId: moduleId,
      sectionId: Validators.slugSectionId(sectionTitle),
      sectionTitle: sectionTitle,
    );

    return _evalRepo.upsertEvaluationResult(
      evaluationId: _generateId('eval_act'),
      resultId: _generateId('eval'),
      sectionId: sectionId,
      teacherId: actor.userId,
      studentId: studentId,
      activityTitle: activityTitle.isEmpty ? 'Comprobación de Lectura' : activityTitle,
      score: score,
      observations: observations,
    );
  }

  Future<EvaluationResultDto> updateResult({
    required AuthContext actor,
    required String resultId,
    required Map<String, dynamic> body,
  }) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Solo los docentes autorizados pueden modificar calificaciones.');
    }

    final existing = await _evalRepo.findResultById(resultId);
    if (existing == null) {
      throw const NotFoundException('Resultado de evaluación no encontrado.');
    }

    final score = body.containsKey('score')
        ? Validators.requireScore(body)
        : existing.score;
    final observations = body.containsKey('observations')
        ? Validators.optionalString(body, 'observations', maxLength: 2000)
        : existing.observations;

    final updated = await _evalRepo.updateResultById(
      resultId: resultId,
      teacherId: actor.userId,
      score: score,
      observations: observations,
    );
    if (updated == null) {
      throw const NotFoundException('Resultado de evaluación no encontrado.');
    }
    return updated;
  }

  Future<void> deleteResult({
    required AuthContext actor,
    required String resultId,
  }) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Solo los docentes autorizados pueden eliminar calificaciones.');
    }
    final deleted = await _evalRepo.deleteResultById(resultId);
    if (!deleted) {
      throw const NotFoundException('Resultado de evaluación no encontrado.');
    }
  }

  Future<Map<String, dynamic>> getAnalytics({
    required AuthContext actor,
    String? studentId,
    String? moduleId,
  }) async {
    final results = await listResults(
      actor: actor,
      studentId: studentId,
      moduleId: moduleId,
    );

    if (results.isEmpty) {
      return {
        'totalEvaluations': 0,
        'evaluatedStudents': 0,
        'averageScore': 0.0,
        'passingRate': 0.0,
        'distribution': {
          'Sobresaliente (90-100)': 0,
          'Bueno (80-89)': 0,
          'Regular (71-79)': 0,
          'Requiere Refuerzo (<71)': 0,
        },
      };
    }

    final totalScore = results.fold<double>(0.0, (sum, r) => sum + r.score);
    final avg = double.parse((totalScore / results.length).toStringAsFixed(1));
    final passing = results.where((r) => r.score >= 71.0).length;
    final uniqueStudents = results.map((r) => r.studentId).toSet().length;

    return {
      'totalEvaluations': results.length,
      'evaluatedStudents': uniqueStudents,
      'averageScore': avg,
      'passingRate':
          double.parse(((passing / results.length) * 100).toStringAsFixed(1)),
      'distribution': {
        'Sobresaliente (90-100)': results.where((r) => r.score >= 90.0).length,
        'Bueno (80-89)':
            results.where((r) => r.score >= 80.0 && r.score < 90.0).length,
        'Regular (71-79)':
            results.where((r) => r.score >= 71.0 && r.score < 80.0).length,
        'Requiere Refuerzo (<71)': results.where((r) => r.score < 71.0).length,
      },
    };
  }

  static String _generateId(String prefix) {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final r = Random.secure().nextInt(9999).toString().padLeft(4, '0');
    return '${prefix}_${ts}_$r';
  }
}
