import 'dart:math';
import '../models/auth_context.dart';
import '../repositories/user_repository.dart';
import '../utils/app_exception.dart';
import '../utils/jwt_service.dart';
import '../utils/password_hasher.dart';

/// Servicio de autenticación segura, registro estudiantil y ciclo de sesiones.
class AuthService {
  final UserRepository _userRepo;
  final JwtService _jwtService;

  AuthService(this._userRepo, this._jwtService);

  /// Inicio de sesión general (estudiantes y docentes).
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String deviceInfo = 'Dispositivo móvil',
  }) async {
    final record = await _userRepo.findAuthUserByEmail(email.trim().toLowerCase());
    if (record == null || !record.isActive) {
      throw const UnauthorizedException('Credenciales inválidas o cuenta inactiva.');
    }

    if (record.passwordHash == '__PROVISION_VIA_BACKEND__') {
      throw const UnauthorizedException(
        'Esta cuenta institucional requiere activación inicial de contraseña segura en el servidor.',
      );
    }

    if (!PasswordHasher.verifyPassword(password, record.passwordHash)) {
      throw const UnauthorizedException('Correo o contraseña incorrectos.');
    }

    return _issueSessionForUser(record, deviceInfo);
  }

  /// Inicio de sesión exclusivo para docentes (bloquea estrictamente el rol estudiante).
  Future<Map<String, dynamic>> loginTeacher({
    required String email,
    required String password,
    String deviceInfo = 'Dispositivo Docente',
  }) async {
    final record = await _userRepo.findAuthUserByEmail(email.trim().toLowerCase());
    if (record == null || !record.isActive) {
      throw const UnauthorizedException(
          'No se encontró una cuenta docente autorizada con este correo.');
    }

    if (record.user.role != 'teacher') {
      throw const ForbiddenException(
        'Acceso denegado: Esta cuenta pertenece al rol de Estudiante. Utilice el acceso para estudiantes.',
      );
    }

    if (record.passwordHash == '__PROVISION_VIA_BACKEND__') {
      throw const UnauthorizedException(
        'Cuenta docente pendiente de aprovisionamiento de contraseña segura en el servidor.',
      );
    }

    if (!PasswordHasher.verifyPassword(password, record.passwordHash)) {
      throw const UnauthorizedException(
          'Contraseña incorrecta. Verifique sus credenciales institucionales.');
    }

    return _issueSessionForUser(record, deviceInfo);
  }

  /// Registro exclusivo de estudiantes. Nunca permite asignar rol docente desde API pública.
  Future<Map<String, dynamic>> registerStudent({
    required String name,
    required String email,
    required String password,
    required String grade,
    String section = 'Sección A',
    String institution = 'Academia Panamá',
    String deviceInfo = 'Dispositivo Estudiantil',
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final existing = await _userRepo.findAuthUserByEmail(cleanEmail);
    if (existing != null) {
      throw const ConflictException(
          'Ya existe una cuenta registrada con este correo electrónico.');
    }

    final hash = PasswordHasher.hashPassword(password);
    final userId = _generateId('usr');

    final userDto = await _userRepo.createStudentUser(
      userId: userId,
      fullName: name.trim(),
      email: cleanEmail,
      passwordHash: hash,
      grade: grade.trim(),
      section: section.trim(),
      institution: institution.trim(),
      deviceInUse: deviceInfo.trim(),
    );

    final perms = await _userRepo.getPermissionsForRole('role_student');
    final record = AuthUserRecord(
      user: userDto,
      roleId: 'role_student',
      passwordHash: hash,
      isActive: true,
      permissions: perms,
    );

    return _issueSessionForUser(record, deviceInfo);
  }

  /// Valida el token Bearer y verifica que la sesión permanezca activa en PostgreSQL.
  Future<AuthContext> authenticateBearerToken(String rawToken) async {
    final claims = _jwtService.verifyToken(rawToken);
    final tokenHash = JwtService.hashToken(rawToken);

    final sessionActive = await _userRepo.isSessionValid(
      sessionId: claims.sessionId,
      userId: claims.userId,
      tokenHash: tokenHash,
    );

    if (!sessionActive) {
      throw const UnauthorizedException('La sesión ha sido revocada o expiró.');
    }

    final record = await _userRepo.findAuthUserById(claims.userId);
    if (record == null || !record.isActive) {
      throw const UnauthorizedException('Usuario inactivo o inexistente.');
    }

    return AuthContext(
      userId: record.user.id,
      roleCode: record.user.role,
      sessionId: claims.sessionId,
      fullName: record.user.name,
      email: record.user.email,
      permissions: record.permissions,
    );
  }

  Future<void> logout(String sessionId) async {
    await _userRepo.revokeSession(sessionId);
  }

  Future<Map<String, dynamic>> _issueSessionForUser(
    AuthUserRecord record,
    String deviceInfo,
  ) async {
    final sessionId = _generateId('ses');
    final now = DateTime.now().toUtc();
    final expiresAt = now.add(_jwtService.tokenTtl);

    final token = _jwtService.issueToken(
      userId: record.user.id,
      roleCode: record.user.role,
      sessionId: sessionId,
      now: now,
    );

    await _userRepo.createSession(
      sessionId: sessionId,
      userId: record.user.id,
      tokenHash: JwtService.hashToken(token),
      deviceInfo: deviceInfo.length > 150 ? deviceInfo.substring(0, 150) : deviceInfo,
      expiresAt: expiresAt,
    );

    final settings = await _userRepo.getUserSettings(record.user.id);

    return {
      'token': token,
      'tokenType': 'Bearer',
      'expiresAt': expiresAt.toIso8601String(),
      'user': record.user.toJson(),
      'permissions': record.permissions.toList(),
      if (settings != null) 'settings': settings,
    };
  }

  static String _generateId(String prefix) {
    final r = Random.secure();
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = r.nextInt(999999).toString().padLeft(6, '0');
    return '${prefix}_${ts}_$rand';
  }
}
