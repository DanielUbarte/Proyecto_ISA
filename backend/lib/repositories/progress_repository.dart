import '../database/query_executor.dart';
import '../models/api_models.dart';

/// Repositorio SQL parametrizado para progreso de lectura, módulos y actividades estudiantiles.
class ProgressRepository {
  final DbExecutor _db;

  ProgressRepository(this._db);

  Future<List<Map<String, dynamic>>> getReadingProgressForStudent(
      String studentId) async {
    final rows = await _db.query(
      '''
      SELECT srp.reading_progress_id, srp.student_id, srp.document_id,
             srp.is_viewed, srp.last_pdf_page, srp.last_opened_at,
             d.title AS document_title
      FROM student_reading_progress srp
      INNER JOIN educational_documents d ON d.document_id = srp.document_id
      WHERE srp.student_id = @studentId
      ORDER BY srp.last_opened_at DESC
      ''',
      parameters: {'studentId': studentId},
    );
    return rows.map((r) => {
      'id': r.columns['reading_progress_id'],
      'studentId': r.columns['student_id'],
      'documentId': r.columns['document_id'],
      'documentTitle': r.columns['document_title'],
      'isViewed': parsePgBool(r.columns['is_viewed']),
      'lastPdfPage': parsePgInt(r.columns['last_pdf_page'], 1),
      'lastOpenedAt': parsePgIsoDate(r.columns['last_opened_at']),
    }).toList(growable: false);
  }

  Future<Map<String, dynamic>> upsertReadingProgress({
    required String readingProgressId,
    required String studentId,
    required String documentId,
    required bool isViewed,
    required int lastPdfPage,
  }) async {
    final rows = await _db.query(
      '''
      INSERT INTO student_reading_progress (
        reading_progress_id, student_id, document_id, is_viewed, last_pdf_page, last_opened_at
      ) VALUES (
        @id, @studentId, @documentId, @isViewed, @lastPdfPage, CURRENT_TIMESTAMP
      )
      ON CONFLICT (student_id, document_id) DO UPDATE SET
        is_viewed = student_reading_progress.is_viewed OR EXCLUDED.is_viewed,
        last_pdf_page = GREATEST(1, EXCLUDED.last_pdf_page),
        last_opened_at = CURRENT_TIMESTAMP
      RETURNING reading_progress_id, student_id, document_id, is_viewed, last_pdf_page, last_opened_at
      ''',
      parameters: {
        'id': readingProgressId,
        'studentId': studentId,
        'documentId': documentId,
        'isViewed': isViewed,
        'lastPdfPage': lastPdfPage,
      },
    );

    final c = rows.first.columns;
    return {
      'id': c['reading_progress_id'],
      'studentId': c['student_id'],
      'documentId': c['document_id'],
      'isViewed': parsePgBool(c['is_viewed']),
      'lastPdfPage': parsePgInt(c['last_pdf_page'], 1),
      'lastOpenedAt': parsePgIsoDate(c['last_opened_at']),
    };
  }

  Future<List<Map<String, dynamic>>> getModuleProgressForStudent(
      String studentId) async {
    final rows = await _db.query(
      '''
      SELECT smp.module_progress_id, smp.student_id, smp.module_id,
             smp.completion_ratio, smp.is_offline_downloaded, smp.updated_at,
             m.title AS module_title
      FROM student_module_progress smp
      INNER JOIN modules m ON m.module_id = smp.module_id
      WHERE smp.student_id = @studentId
      ORDER BY m.code ASC
      ''',
      parameters: {'studentId': studentId},
    );
    return rows.map((r) => {
      'id': r.columns['module_progress_id'],
      'studentId': r.columns['student_id'],
      'moduleId': r.columns['module_id'],
      'moduleTitle': r.columns['module_title'],
      'completionRatio': parsePgDouble(r.columns['completion_ratio']),
      'isOfflineDownloaded': parsePgBool(r.columns['is_offline_downloaded']),
      'updatedAt': parsePgIsoDate(r.columns['updated_at']),
    }).toList(growable: false);
  }

  Future<Map<String, dynamic>> upsertModuleProgress({
    required String moduleProgressId,
    required String studentId,
    required String moduleId,
    required double completionRatio,
    required bool isOfflineDownloaded,
  }) async {
    final rows = await _db.query(
      '''
      INSERT INTO student_module_progress (
        module_progress_id, student_id, module_id, completion_ratio,
        is_offline_downloaded, updated_at
      ) VALUES (
        @id, @studentId, @moduleId, @ratio, @offline, CURRENT_TIMESTAMP
      )
      ON CONFLICT (student_id, module_id) DO UPDATE SET
        completion_ratio = EXCLUDED.completion_ratio,
        is_offline_downloaded = EXCLUDED.is_offline_downloaded,
        updated_at = CURRENT_TIMESTAMP
      RETURNING module_progress_id, student_id, module_id, completion_ratio, is_offline_downloaded, updated_at
      ''',
      parameters: {
        'id': moduleProgressId,
        'studentId': studentId,
        'moduleId': moduleId,
        'ratio': completionRatio,
        'offline': isOfflineDownloaded,
      },
    );
    final c = rows.first.columns;
    return {
      'id': c['module_progress_id'],
      'studentId': c['student_id'],
      'moduleId': c['module_id'],
      'completionRatio': parsePgDouble(c['completion_ratio']),
      'isOfflineDownloaded': parsePgBool(c['is_offline_downloaded']),
      'updatedAt': parsePgIsoDate(c['updated_at']),
    };
  }

  Future<List<Map<String, dynamic>>> listStudentActivities(
    String studentId, {
    int limit = 25,
  }) async {
    final rows = await _db.query(
      '''
      SELECT activity_id, student_id, module_id, document_id, activity_type,
             title, detail_text, duration_minutes, score_label, occurred_at
      FROM student_activities
      WHERE student_id = @studentId
      ORDER BY occurred_at DESC
      LIMIT @limit
      ''',
      parameters: {'studentId': studentId, 'limit': limit},
    );
    return rows.map((r) => {
      'id': r.columns['activity_id'],
      'studentId': r.columns['student_id'],
      'moduleId': r.columns['module_id'],
      'documentId': r.columns['document_id'],
      'activityType': r.columns['activity_type'],
      'title': r.columns['title'],
      'detailText': r.columns['detail_text'] ?? '',
      'durationMinutes': parsePgInt(r.columns['duration_minutes']),
      'scoreLabel': r.columns['score_label'] ?? '',
      'occurredAt': parsePgIsoDate(r.columns['occurred_at']),
    }).toList(growable: false);
  }

  Future<Map<String, dynamic>> recordActivity({
    required String activityId,
    required String studentId,
    String? moduleId,
    String? documentId,
    required String activityType,
    required String title,
    String detailText = '',
    int durationMinutes = 0,
    String scoreLabel = '',
  }) async {
    final rows = await _db.query(
      '''
      INSERT INTO student_activities (
        activity_id, student_id, module_id, document_id, activity_type,
        title, detail_text, duration_minutes, score_label
      ) VALUES (
        @id, @studentId, @moduleId, @documentId, @activityType,
        @title, @detailText, @durationMinutes, @scoreLabel
      )
      RETURNING activity_id, student_id, module_id, document_id, activity_type,
                title, detail_text, duration_minutes, score_label, occurred_at
      ''',
      parameters: {
        'id': activityId,
        'studentId': studentId,
        'moduleId': moduleId,
        'documentId': documentId,
        'activityType': activityType,
        'title': title,
        'detailText': detailText,
        'durationMinutes': durationMinutes,
        'scoreLabel': scoreLabel,
      },
    );
    final c = rows.first.columns;
    return {
      'id': c['activity_id'],
      'studentId': c['student_id'],
      'moduleId': c['module_id'],
      'documentId': c['document_id'],
      'activityType': c['activity_type'],
      'title': c['title'],
      'detailText': c['detail_text'] ?? '',
      'durationMinutes': parsePgInt(c['duration_minutes']),
      'scoreLabel': c['score_label'] ?? '',
      'occurredAt': parsePgIsoDate(c['occurred_at']),
    };
  }
}
