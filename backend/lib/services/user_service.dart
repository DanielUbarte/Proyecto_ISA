import '../models/api_models.dart';
import '../models/auth_context.dart';
import '../repositories/progress_repository.dart';
import '../repositories/user_repository.dart';
import '../utils/app_exception.dart';
import '../utils/validators.dart';

/// Servicio de lógica de negocio para perfiles, seguimiento estudiantil y configuraciones.
class UserService {
  final UserRepository _userRepo;
  final ProgressRepository _progressRepo;

  UserService(this._userRepo, this._progressRepo);

  Future<UserDto> getProfile(String userId) async {
    final record = await _userRepo.findAuthUserById(userId);
    if (record == null) {
      throw const NotFoundException('Usuario no encontrado.');
    }
    return record.user;
  }

  Future<UserDto> updateProfile({
    required AuthContext actor,
    required String targetUserId,
    String? fullName,
    String? email,
    String? avatarUrl,
    String? deviceInUse,
  }) async {
    if (actor.userId != targetUserId && !actor.isTeacher) {
      throw const ForbiddenException(
          'Solo puede modificar su propio perfil de usuario.');
    }
    final updated = await _userRepo.updateUserProfile(
      userId: targetUserId,
      fullName: fullName,
      email: email,
      avatarUrl: avatarUrl,
      deviceInUse: deviceInUse,
    );
    if (updated == null) {
      throw const NotFoundException('Usuario no encontrado.');
    }
    return updated;
  }

  Future<List<Map<String, dynamic>>> listStudents({
    required AuthContext actor,
    String? grade,
    String? status,
  }) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Solo los docentes autorizados pueden consultar el listado general de estudiantes.');
    }
    final rows = await _userRepo.listStudentsTracking(
      grade: grade,
      trackingStatus: status,
    );
    return rows.map(_formatStudentTrackingRow).toList(growable: false);
  }

  Future<Map<String, dynamic>> getStudentDetail({
    required AuthContext actor,
    required String studentId,
  }) async {
    if (!actor.isTeacher && actor.userId != studentId) {
      throw const ForbiddenException(
          'No tiene permisos para consultar el seguimiento de otro estudiante.');
    }

    final row = await _userRepo.getStudentTrackingById(studentId);
    if (row == null) {
      throw const NotFoundException('Estudiante no encontrado.');
    }

    final activities = await _progressRepo.listStudentActivities(studentId);
    final readingProgress =
        await _progressRepo.getReadingProgressForStudent(studentId);
    final moduleProgress =
        await _progressRepo.getModuleProgressForStudent(studentId);

    final formatted = _formatStudentTrackingRow(row);
    formatted['activities'] = activities;
    formatted['readingProgress'] = readingProgress;
    formatted['moduleProgressDetail'] = moduleProgress;
    return formatted;
  }

  Future<List<Map<String, dynamic>>> listTeachers(AuthContext actor) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Acceso restringido a personal docente autorizado.');
    }
    final rows = await _userRepo.listTeachers();
    return rows.map((r) => {
      'id': r['user_id'],
      'name': r['full_name'],
      'email': r['email'],
      'institution': r['institution'],
      'department': r['department'],
      'academicTitle': r['academic_title'],
      'isMeducaVerified': parsePgBool(r['is_meduca_verified']),
      'verifiedAt':
          r['verified_at'] != null ? parsePgIsoDate(r['verified_at']) : null,
    }).toList(growable: false);
  }

  Future<Map<String, dynamic>> getSettings(String userId) async {
    final existing = await _userRepo.getUserSettings(userId);
    if (existing != null) return existing;
    return _userRepo.upsertUserSettings(
      userId: userId,
      notificationsEnabled: true,
      autoDownloadWifi: true,
      darkMode: false,
      ttsEnabled: true,
      ttsVoice: 'Español panameño',
      textSize: 'Normal',
    );
  }

  Future<Map<String, dynamic>> updateSettings({
    required String userId,
    required Map<String, dynamic> body,
  }) async {
    final current = await getSettings(userId);
    final textSize = body.containsKey('textSize')
        ? Validators.requireNonEmptyString(body, 'textSize', maxLength: 20)
        : current['textSize'] as String;

    if (!Validators.allowedTextSizes.contains(textSize)) {
      throw const ValidationException(
          'Tamaño de texto no válido. Valores permitidos: Normal, A+, Grande.');
    }

    return _userRepo.upsertUserSettings(
      userId: userId,
      notificationsEnabled: Validators.optionalBool(
          body, 'notificationsEnabled', current['notificationsEnabled'] as bool),
      autoDownloadWifi: Validators.optionalBool(
          body, 'autoDownloadWifi', current['autoDownloadWifi'] as bool),
      darkMode:
          Validators.optionalBool(body, 'darkMode', current['darkMode'] as bool),
      ttsEnabled: Validators.optionalBool(
          body, 'ttsEnabled', current['ttsEnabled'] as bool),
      ttsVoice: body.containsKey('ttsVoice')
          ? Validators.requireNonEmptyString(body, 'ttsVoice', maxLength: 64)
          : current['ttsVoice'] as String,
      textSize: textSize,
    );
  }

  Map<String, dynamic> _formatStudentTrackingRow(Map<String, dynamic> r) {
    final hours = parsePgDouble(r['total_study_hours']);
    return {
      'id': r['user_id'],
      'name': r['full_name'],
      'email': r['email'],
      'institution': r['institution'],
      'grade': r['grade'] ?? '11° Grado',
      'section': r['section'] ?? 'Sección A',
      'academicLevel': parsePgInt(r['academic_level'], 1),
      'levelTitle': r['level_title'] ?? 'Historiador Inicial Nivel 1',
      'progress': parsePgDouble(r['active_module_progress']),
      'studyHours': '${hours.toStringAsFixed(1)}h',
      'totalStudyHoursNumeric': hours,
      'lastActive': parsePgIsoDate(r['last_active_at']),
      'status': r['tracking_status'] ?? 'Activo',
      'activeModule': r['active_module_title'] ?? 'Panamá Contemporánea',
      'documentsRead': parsePgInt(r['documents_read']),
    };
  }
}
