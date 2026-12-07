import 'dart:math';
import '../models/auth_context.dart';
import '../repositories/progress_repository.dart';
import '../utils/app_exception.dart';
import '../utils/validators.dart';

/// Servicio de progreso de lectura, avance modular y registro de actividades.
class ProgressService {
  final ProgressRepository _progressRepo;

  ProgressService(this._progressRepo);

  Future<List<Map<String, dynamic>>> getReadingProgress({
    required AuthContext actor,
    String? studentId,
  }) {
    final targetId = _resolveTargetStudent(actor, studentId);
    return _progressRepo.getReadingProgressForStudent(targetId);
  }

  Future<Map<String, dynamic>> upsertReadingProgress({
    required AuthContext actor,
    required Map<String, dynamic> body,
  }) async {
    final studentId = _resolveTargetStudent(
      actor,
      body['studentId'] as String?,
    );
    final documentId = Validators.requireNonEmptyString(body, 'documentId',
        label: 'documento', maxLength: 80);
    final isViewed = Validators.optionalBool(body, 'isViewed', true);
    final lastPdfPage = body.containsKey('lastPdfPage')
        ? Validators.requirePositiveInt(body, 'lastPdfPage', min: 1, max: 10000)
        : 1;

    return _progressRepo.upsertReadingProgress(
      readingProgressId: 'srp_${studentId}_$documentId',
      studentId: studentId,
      documentId: documentId,
      isViewed: isViewed,
      lastPdfPage: lastPdfPage,
    );
  }

  Future<List<Map<String, dynamic>>> getModuleProgress({
    required AuthContext actor,
    String? studentId,
  }) {
    final targetId = _resolveTargetStudent(actor, studentId);
    return _progressRepo.getModuleProgressForStudent(targetId);
  }

  Future<Map<String, dynamic>> upsertModuleProgress({
    required AuthContext actor,
    required String moduleId,
    required Map<String, dynamic> body,
  }) async {
    final studentId = _resolveTargetStudent(
      actor,
      body['studentId'] as String?,
    );
    final rawRatio = body['completionRatio'];
    final ratio = rawRatio is num ? rawRatio.toDouble() : 0.0;
    if (ratio < 0.0 || ratio > 1.0) {
      throw const ValidationException(
          'El progreso modular debe estar comprendido entre 0.0 y 1.0.');
    }
    final isOffline =
        Validators.optionalBool(body, 'isOfflineDownloaded', false);

    return _progressRepo.upsertModuleProgress(
      moduleProgressId: 'smp_${studentId}_$moduleId',
      studentId: studentId,
      moduleId: moduleId,
      completionRatio: double.parse(ratio.toStringAsFixed(3)),
      isOfflineDownloaded: isOffline,
    );
  }

  Future<List<Map<String, dynamic>>> listActivities({
    required AuthContext actor,
    String? studentId,
  }) {
    final targetId = _resolveTargetStudent(actor, studentId);
    return _progressRepo.listStudentActivities(targetId);
  }

  Future<Map<String, dynamic>> recordActivity({
    required AuthContext actor,
    required Map<String, dynamic> body,
  }) async {
    final studentId = _resolveTargetStudent(
      actor,
      body['studentId'] as String?,
    );
    final type = Validators.requireNonEmptyString(body, 'activityType',
        label: 'tipo de actividad', maxLength: 32);
    if (!Validators.allowedActivityTypes.contains(type)) {
      throw const ValidationException('Tipo de actividad no válido.');
    }
    final title = Validators.requireNonEmptyString(body, 'title',
        label: 'título', maxLength: 250);
    final detail = Validators.optionalString(body, 'detailText', maxLength: 2000);
    final duration = body['durationMinutes'] is int
        ? (body['durationMinutes'] as int).clamp(0, 1440)
        : 0;
    final scoreLabel =
        Validators.optionalString(body, 'scoreLabel', maxLength: 40);

    final ts = DateTime.now().microsecondsSinceEpoch;
    final r = Random.secure().nextInt(9999).toString().padLeft(4, '0');

    return _progressRepo.recordActivity(
      activityId: 'act_${ts}_$r',
      studentId: studentId,
      moduleId: body['moduleId'] as String?,
      documentId: body['documentId'] as String?,
      activityType: type,
      title: title,
      detailText: detail,
      durationMinutes: duration,
      scoreLabel: scoreLabel,
    );
  }

  String _resolveTargetStudent(AuthContext actor, String? requestedStudentId) {
    if (requestedStudentId != null &&
        requestedStudentId.trim().isNotEmpty &&
        requestedStudentId != actor.userId) {
      if (!actor.isTeacher) {
        throw const ForbiddenException(
            'Un estudiante solo puede consultar o registrar su propio progreso.');
      }
      return requestedStudentId.trim();
    }
    return actor.userId;
  }
}
