import '../database/query_executor.dart';
import '../models/api_models.dart';

/// Registro interno de autenticación con hash de contraseña (nunca expuesto por API).
class AuthUserRecord {
  final UserDto user;
  final String roleId;
  final String passwordHash;
  final bool isActive;
  final Set<String> permissions;

  const AuthUserRecord({
    required this.user,
    required this.roleId,
    required this.passwordHash,
    required this.isActive,
    required this.permissions,
  });
}

/// Repositorio SQL parametrizado para usuarios, roles, sesiones y configuraciones.
class UserRepository {
  final DbExecutor _db;

  UserRepository(this._db);

  static const String _selectUserJoined = '''
SELECT u.user_id, u.role_id, u.full_name, u.email, u.password_hash,
       u.institution, u.avatar_url, u.device_in_use, u.is_active,
       r.code AS role_code,
       sp.grade, sp.section, sp.academic_level, sp.level_title,
       sp.total_study_hours, sp.tracking_status, sp.active_module_id, sp.last_active_at,
       tp.department, tp.academic_title, tp.is_meduca_verified
FROM users u
INNER JOIN roles r ON r.role_id = u.role_id
LEFT JOIN student_profiles sp ON sp.student_id = u.user_id
LEFT JOIN teacher_profiles tp ON tp.teacher_id = u.user_id
''';

  Future<AuthUserRecord?> findAuthUserByEmail(String email) async {
    final rows = await _db.query(
      '$_selectUserJoined WHERE LOWER(u.email) = LOWER(@email) LIMIT 1',
      parameters: {'email': email.trim()},
    );
    if (rows.isEmpty) return null;
    return _mapAuthRecord(rows.first.columns);
  }

  Future<AuthUserRecord?> findAuthUserById(String userId) async {
    final rows = await _db.query(
      '$_selectUserJoined WHERE u.user_id = @userId LIMIT 1',
      parameters: {'userId': userId},
    );
    if (rows.isEmpty) return null;
    return _mapAuthRecord(rows.first.columns);
  }

  Future<Set<String>> getPermissionsForRole(String roleId) async {
    final rows = await _db.query(
      '''
      SELECT p.code
      FROM role_permissions rp
      INNER JOIN permissions p ON p.permission_id = rp.permission_id
      WHERE rp.role_id = @roleId
      ''',
      parameters: {'roleId': roleId},
    );
    return rows
        .map((r) => r.columns['code'] as String?)
        .whereType<String>()
        .toSet();
  }

  Future<AuthUserRecord> _mapAuthRecord(Map<String, dynamic> col) async {
    final roleId = col['role_id'] as String;
    final perms = await getPermissionsForRole(roleId);
    return AuthUserRecord(
      user: UserDto.fromRow(col),
      roleId: roleId,
      passwordHash: col['password_hash'] as String? ?? '',
      isActive: parsePgBool(col['is_active'], true),
      permissions: perms,
    );
  }

  /// Registra un nuevo usuario estrictamente con rol de estudiante (`role_student`)
  /// y crea su perfil estudiantil y preferencias iniciales de manera atómica.
  Future<UserDto> createStudentUser({
    required String userId,
    required String fullName,
    required String email,
    required String passwordHash,
    required String grade,
    String section = 'Sección A',
    String institution = 'Academia Panamá',
    String deviceInUse = 'Dispositivo Estudiantil',
  }) async {
    return _db.runInTransaction((tx) async {
      await tx.execute(
        '''
        INSERT INTO users (
          user_id, role_id, full_name, email, password_hash,
          institution, device_in_use, is_active
        ) VALUES (
          @userId, 'role_student', @fullName, LOWER(@email), @passwordHash,
          @institution, @deviceInUse, TRUE
        )
        ''',
        parameters: {
          'userId': userId,
          'fullName': fullName,
          'email': email.trim(),
          'passwordHash': passwordHash,
          'institution': institution,
          'deviceInUse': deviceInUse,
        },
      );

      await tx.execute(
        '''
        INSERT INTO student_profiles (
          student_id, grade, section, academic_level, level_title,
          total_study_hours, tracking_status, active_module_id
        ) VALUES (
          @studentId, @grade, @section, 1, 'Historiador Inicial Nivel 1',
          0.00, 'Activo', 'mod_contemporanea'
        )
        ''',
        parameters: {
          'studentId': userId,
          'grade': grade,
          'section': section,
        },
      );

      await tx.execute(
        'INSERT INTO user_settings (user_id) VALUES (@userId) ON CONFLICT (user_id) DO NOTHING',
        parameters: {'userId': userId},
      );

      final rows = await tx.query(
        '$_selectUserJoined WHERE u.user_id = @userId LIMIT 1',
        parameters: {'userId': userId},
      );
      return UserDto.fromRow(rows.first.columns);
    });
  }

  Future<UserDto?> updateUserProfile({
    required String userId,
    String? fullName,
    String? email,
    String? avatarUrl,
    String? deviceInUse,
  }) async {
    await _db.execute(
      '''
      UPDATE users
      SET full_name = COALESCE(@fullName, full_name),
          email = COALESCE(LOWER(@email), email),
          avatar_url = COALESCE(@avatarUrl, avatar_url),
          device_in_use = COALESCE(@deviceInUse, device_in_use),
          updated_at = CURRENT_TIMESTAMP
      WHERE user_id = @userId
      ''',
      parameters: {
        'userId': userId,
        'fullName': fullName,
        'email': email,
        'avatarUrl': avatarUrl,
        'deviceInUse': deviceInUse,
      },
    );
    final updated = await findAuthUserById(userId);
    return updated?.user;
  }

  Future<int> updatePasswordHash(String userId, String newPasswordHash) {
    return _db.execute(
      '''
      UPDATE users
      SET password_hash = @hash, updated_at = CURRENT_TIMESTAMP
      WHERE user_id = @userId
      ''',
      parameters: {'userId': userId, 'hash': newPasswordHash},
    );
  }

  static const String pendingProvisionMarker = '__PROVISION_VIA_BACKEND__';

  /// Lista las cuentas pendientes de aprovisionamiento sin exponer hashes.
  Future<List<Map<String, dynamic>>> findPendingProvisionUsers() async {
    final rows = await _db.query(
      '''
      SELECT u.user_id, u.email, r.code AS role_code
      FROM users u
      INNER JOIN roles r ON r.role_id = u.role_id
      WHERE u.password_hash = @marker
      ORDER BY r.code DESC, u.user_id ASC
      ''',
      parameters: {'marker': pendingProvisionMarker},
    );
    return rows.map((r) => r.columns).toList(growable: false);
  }

  /// Actualiza el hash únicamente si la cuenta conserva el marcador pendiente.
  /// Garantiza a nivel SQL que cuentas ya aprovisionadas no sean sobrescritas.
  Future<int> provisionPendingPasswordHash(
    String userId,
    String newPasswordHash,
  ) {
    return _db.execute(
      '''
      UPDATE users
      SET password_hash = @hash, updated_at = CURRENT_TIMESTAMP
      WHERE user_id = @userId
        AND password_hash = @marker
      ''',
      parameters: {
        'userId': userId,
        'hash': newPasswordHash,
        'marker': pendingProvisionMarker,
      },
    );
  }

  // ---- Gestión de sesiones (user_sessions) ----

  Future<void> createSession({
    required String sessionId,
    required String userId,
    required String tokenHash,
    required String deviceInfo,
    required DateTime expiresAt,
  }) async {
    await _db.execute(
      '''
      INSERT INTO user_sessions (session_id, user_id, token_hash, device_info, expires_at)
      VALUES (@sessionId, @userId, @tokenHash, @deviceInfo, @expiresAt)
      ''',
      parameters: {
        'sessionId': sessionId,
        'userId': userId,
        'tokenHash': tokenHash,
        'deviceInfo': deviceInfo,
        'expiresAt': expiresAt.toUtc(),
      },
    );
  }

  Future<bool> isSessionValid({
    required String sessionId,
    required String userId,
    required String tokenHash,
  }) async {
    final rows = await _db.query(
      '''
      SELECT session_id
      FROM user_sessions
      WHERE session_id = @sessionId
        AND user_id = @userId
        AND token_hash = @tokenHash
        AND revoked_at IS NULL
        AND expires_at > CURRENT_TIMESTAMP
      LIMIT 1
      ''',
      parameters: {
        'sessionId': sessionId,
        'userId': userId,
        'tokenHash': tokenHash,
      },
    );
    return rows.isNotEmpty;
  }

  Future<void> revokeSession(String sessionId) async {
    await _db.execute(
      '''
      UPDATE user_sessions
      SET revoked_at = CURRENT_TIMESTAMP
      WHERE session_id = @sessionId AND revoked_at IS NULL
      ''',
      parameters: {'sessionId': sessionId},
    );
  }

  // ---- Directorio y seguimiento de estudiantes / docentes ----

  Future<List<Map<String, dynamic>>> listStudentsTracking({
    String? grade,
    String? trackingStatus,
  }) async {
    final rows = await _db.query(
      '''
      SELECT u.user_id, u.full_name, u.email, u.institution,
             sp.grade, sp.section, sp.academic_level, sp.level_title,
             sp.total_study_hours, sp.tracking_status, sp.active_module_id,
             sp.last_active_at,
             COALESCE(m.title, 'Panamá Contemporánea') AS active_module_title,
             COALESCE(smp.completion_ratio, 0.0) AS active_module_progress,
             COALESCE((
               SELECT COUNT(*)
               FROM student_reading_progress srp
               WHERE srp.student_id = sp.student_id AND srp.is_viewed = TRUE
             ), 0) AS documents_read
      FROM student_profiles sp
      INNER JOIN users u ON u.user_id = sp.student_id
      LEFT JOIN modules m ON m.module_id = sp.active_module_id
      LEFT JOIN student_module_progress smp
        ON smp.student_id = sp.student_id AND smp.module_id = sp.active_module_id
      WHERE u.is_active = TRUE
        AND (@grade::text IS NULL OR sp.grade = @grade)
        AND (@status::text IS NULL OR sp.tracking_status = @status)
      ORDER BY u.full_name ASC
      ''',
      parameters: {'grade': grade, 'status': trackingStatus},
    );
    return rows.map((r) => r.columns).toList(growable: false);
  }

  Future<Map<String, dynamic>?> getStudentTrackingById(String studentId) async {
    final rows = await _db.query(
      '''
      SELECT u.user_id, u.full_name, u.email, u.institution,
             sp.grade, sp.section, sp.academic_level, sp.level_title,
             sp.total_study_hours, sp.tracking_status, sp.active_module_id,
             sp.last_active_at,
             COALESCE(m.title, 'Panamá Contemporánea') AS active_module_title,
             COALESCE(smp.completion_ratio, 0.0) AS active_module_progress,
             COALESCE((
               SELECT COUNT(*)
               FROM student_reading_progress srp
               WHERE srp.student_id = sp.student_id AND srp.is_viewed = TRUE
             ), 0) AS documents_read
      FROM student_profiles sp
      INNER JOIN users u ON u.user_id = sp.student_id
      LEFT JOIN modules m ON m.module_id = sp.active_module_id
      LEFT JOIN student_module_progress smp
        ON smp.student_id = sp.student_id AND smp.module_id = sp.active_module_id
      WHERE sp.student_id = @studentId
      LIMIT 1
      ''',
      parameters: {'studentId': studentId},
    );
    return rows.isEmpty ? null : rows.first.columns;
  }

  Future<List<Map<String, dynamic>>> listTeachers() async {
    final rows = await _db.query(
      '''
      SELECT u.user_id, u.full_name, u.email, u.institution,
             tp.department, tp.academic_title, tp.is_meduca_verified, tp.verified_at
      FROM teacher_profiles tp
      INNER JOIN users u ON u.user_id = tp.teacher_id
      WHERE u.is_active = TRUE
      ORDER BY u.full_name ASC
      ''',
    );
    return rows.map((r) => r.columns).toList(growable: false);
  }

  // ---- Configuraciones de usuario (user_settings) ----

  Future<Map<String, dynamic>?> getUserSettings(String userId) async {
    final rows = await _db.query(
      '''
      SELECT user_id, notifications_enabled, auto_download_wifi,
             dark_mode, tts_enabled, tts_voice, text_size, updated_at
      FROM user_settings
      WHERE user_id = @userId
      LIMIT 1
      ''',
      parameters: {'userId': userId},
    );
    if (rows.isEmpty) return null;
    final c = rows.first.columns;
    return {
      'userId': c['user_id'],
      'notificationsEnabled': parsePgBool(c['notifications_enabled'], true),
      'autoDownloadWifi': parsePgBool(c['auto_download_wifi'], true),
      'darkMode': parsePgBool(c['dark_mode'], false),
      'ttsEnabled': parsePgBool(c['tts_enabled'], true),
      'ttsVoice': c['tts_voice'] as String? ?? 'Español panameño',
      'textSize': c['text_size'] as String? ?? 'Normal',
      'updatedAt': parsePgIsoDate(c['updated_at']),
    };
  }

  Future<Map<String, dynamic>> upsertUserSettings({
    required String userId,
    required bool notificationsEnabled,
    required bool autoDownloadWifi,
    required bool darkMode,
    required bool ttsEnabled,
    required String ttsVoice,
    required String textSize,
  }) async {
    await _db.execute(
      '''
      INSERT INTO user_settings (
        user_id, notifications_enabled, auto_download_wifi,
        dark_mode, tts_enabled, tts_voice, text_size, updated_at
      ) VALUES (
        @userId, @notifications, @autoWifi,
        @darkMode, @ttsEnabled, @ttsVoice, @textSize, CURRENT_TIMESTAMP
      )
      ON CONFLICT (user_id) DO UPDATE SET
        notifications_enabled = EXCLUDED.notifications_enabled,
        auto_download_wifi = EXCLUDED.auto_download_wifi,
        dark_mode = EXCLUDED.dark_mode,
        tts_enabled = EXCLUDED.tts_enabled,
        tts_voice = EXCLUDED.tts_voice,
        text_size = EXCLUDED.text_size,
        updated_at = CURRENT_TIMESTAMP
      ''',
      parameters: {
        'userId': userId,
        'notifications': notificationsEnabled,
        'autoWifi': autoDownloadWifi,
        'darkMode': darkMode,
        'ttsEnabled': ttsEnabled,
        'ttsVoice': ttsVoice,
        'textSize': textSize,
      },
    );
    return (await getUserSettings(userId))!;
  }
}
