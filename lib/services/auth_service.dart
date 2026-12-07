import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api/api_client.dart';
import 'settings_service.dart';

/// Servicio de Autenticación y Autorización basada en Roles (RBAC).
/// Se integra progresivamente con el backend REST (PostgreSQL) mediante HTTP
/// manteniendo respaldo offline en SharedPreferences.
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const String _sessionKey = 'ph_auth_user_session_v1';
  static const String _usersRegistryKey = 'ph_users_registry_v1';

  final ApiClient _api = ApiClient();

  UserModel? _currentUser = UserModel.mock();
  bool _isSessionLoaded = false;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isTeacher => _currentUser?.isTeacher ?? false;
  bool get isStudent => _currentUser?.isStudent ?? false;

  // Credenciales autorizadas para docentes institucionales MEDUCA / Panamá Histórica (respaldo offline)
  static final Map<String, _CredentialAccount> _authorizedTeachers = {
    'profesor.historica@meduca.gob.pa': _CredentialAccount(
      password: '12345678',
      user: UserModel.mockTeacher(
        id: 'doc_001',
        name: 'Prof. Alejandro Méndez',
        email: 'profesor.historica@meduca.gob.pa',
        institution: 'Instituto Nacional de Panamá',
      ),
    ),
    'docente@meduca.edu.pa': _CredentialAccount(
      password: '12345678',
      user: UserModel.mockTeacher(
        id: 'doc_002',
        name: 'Prof. Carmen Guardia',
        email: 'docente@meduca.edu.pa',
        institution: 'Colegio José Antonio Remón Cantera',
      ),
    ),
    'profesor@academia.edu.pa': _CredentialAccount(
      password: '12345678',
      user: UserModel.mockTeacher(
        id: 'doc_003',
        name: 'Prof. Ricardo Bermúdez',
        email: 'profesor@academia.edu.pa',
        institution: 'Academia Panamá',
      ),
    ),
  };

  // Credenciales predeterminadas para estudiantes (respaldo offline)
  static final Map<String, _CredentialAccount> _defaultStudents = {
    'estudiante@academia.pa': const _CredentialAccount(
      password: '12345678',
      user: UserModel(
        id: 'usr_001',
        name: 'Ricardo Arias',
        email: 'estudiante@academia.pa',
        grade: '11° Grado',
        institution: 'Academia Panamá',
        level: 15,
        levelTitle: 'Historiador Nivel 15',
        deviceInUse: 'iPhone 13 (Apple Inc.)',
        avatarUrl: '',
        role: UserRole.student,
      ),
    ),
    'r.arias@academia.edu.pa': _CredentialAccount(
      password: '12345678',
      user: UserModel.mock(),
    ),
  };

  /// Carga la sesión persistida desde SharedPreferences y sincroniza con el backend si hay token activo.
  Future<UserModel?> loadSession() async {
    await _api.loadToken();

    if (!_isSessionLoaded || _currentUser == null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final userJson = prefs.getString(_sessionKey);

        if (userJson != null && userJson.isNotEmpty) {
          final Map<String, dynamic> data = jsonDecode(userJson);
          _currentUser = UserModel.fromJson(data);
        }
      } catch (_) {}
    }

    if (_api.isBackendAvailable && _api.hasToken) {
      try {
        final data = await _api.get('/api/auth/me');
        if (data is Map<String, dynamic> && data['user'] is Map<String, dynamic>) {
          _currentUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
          await _saveSession(_currentUser!);
          if (data['settings'] is Map<String, dynamic>) {
            await SettingsService()
                .applyRemoteSettings(data['settings'] as Map<String, dynamic>);
          }
        }
      } on ApiServerException {
        // Sesión revocada o inválida en el servidor: conservar limpieza de token hecha por ApiClient
      } on ApiNetworkException {
        // Sin conexión al backend: mantener sesión local offline
      }
    }

    _isSessionLoaded = true;
    return _currentUser;
  }

  /// Inicia sesión general (estudiantes y docentes).
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanEmail.isEmpty || cleanPass.isEmpty) {
      throw Exception('Por favor ingrese correo y contraseña.');
    }

    if (_api.isBackendAvailable) {
      try {
        final data = await _api.post(
          '/api/auth/login',
          body: {'email': cleanEmail, 'password': cleanPass},
          requireAuthToken: false,
        );
        return await _applyRemoteAuthPayload(data);
      } on ApiServerException catch (e) {
        throw Exception(e.message);
      } on ApiNetworkException {
        // Fallback automático a verificación offline cuando no hay red
      }
    }

    await Future.delayed(const Duration(milliseconds: 300));

    // 1. Comprobar si corresponde a un docente institucional autorizado
    if (_authorizedTeachers.containsKey(cleanEmail)) {
      final cred = _authorizedTeachers[cleanEmail]!;
      if (cred.password == cleanPass) {
        _currentUser = cred.user;
        await _saveSession(_currentUser!);
        return _currentUser!;
      } else {
        throw Exception('Contraseña incorrecta para la cuenta docente institucional.');
      }
    }

    // 2. Si el correo explícitamente denota rol docente
    if (cleanEmail.contains('docente') || cleanEmail.contains('profesor')) {
      _currentUser = UserModel.mockTeacher(
        email: cleanEmail,
        name: cleanEmail.contains('guardia') ? 'Prof. Carmen Guardia' : 'Prof. Docente Autorizado',
      );
      await _saveSession(_currentUser!);
      return _currentUser!;
    }

    // 3. Estudiante (permite autenticación estudiantil)
    final dynamicUser = await _getRegisteredStudent(cleanEmail, cleanPass);
    if (dynamicUser != null) {
      _currentUser = dynamicUser;
      await _saveSession(_currentUser!);
      return _currentUser!;
    }

    final defaultStudent = _defaultStudents[cleanEmail]?.user;
    if (defaultStudent != null) {
      _currentUser = defaultStudent.copyWith(email: cleanEmail);
      await _saveSession(_currentUser!);
      return _currentUser!;
    }

    _currentUser = UserModel.mock().copyWith(
      email: cleanEmail,
      role: UserRole.student,
    );
    await _saveSession(_currentUser!);
    return _currentUser!;
  }

  /// Inicia sesión exclusivo para DOCENTES.
  Future<UserModel> signInTeacher({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanEmail.isEmpty || cleanPass.isEmpty) {
      throw Exception('Por favor ingrese correo y contraseña.');
    }

    if (_api.isBackendAvailable) {
      try {
        final data = await _api.post(
          '/api/auth/teacher/login',
          body: {'email': cleanEmail, 'password': cleanPass},
          requireAuthToken: false,
        );
        return await _applyRemoteAuthPayload(data);
      } on ApiServerException catch (e) {
        throw Exception(e.message);
      } on ApiNetworkException {
        // Fallback offline cuando no hay conectividad al servidor
      }
    }

    await Future.delayed(const Duration(milliseconds: 300));

    if (_defaultStudents.containsKey(cleanEmail)) {
      throw Exception(
        'Acceso denegado: Esta cuenta pertenece al rol de Estudiante. Utilice el acceso para estudiantes.',
      );
    }

    if (_authorizedTeachers.containsKey(cleanEmail)) {
      final cred = _authorizedTeachers[cleanEmail]!;
      if (cred.password != cleanPass) {
        throw Exception('Contraseña incorrecta. Verifique sus credenciales institucionales.');
      }
      _currentUser = cred.user;
      await _saveSession(_currentUser!);
      return _currentUser!;
    }

    if (cleanEmail.endsWith('@meduca.gob.pa') ||
        cleanEmail.endsWith('@meduca.edu.pa') ||
        cleanEmail.contains('docente') ||
        cleanEmail.contains('profesor')) {
      _currentUser = UserModel.mockTeacher(
        email: cleanEmail,
        name: 'Prof. Docente Autorizado',
      );
      await _saveSession(_currentUser!);
      return _currentUser!;
    }

    throw Exception(
      'No se encontró una cuenta de docente autorizada con este correo. Contacte a la administración del MEDUCA.',
    );
  }

  /// Registro exclusivo de estudiantes.
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String grade,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (email.isEmpty || password.isEmpty || name.isEmpty) {
      throw Exception('Todos los campos son obligatorios.');
    }

    if (_api.isBackendAvailable) {
      try {
        final data = await _api.post(
          '/api/auth/register',
          body: {
            'name': name.trim(),
            'email': cleanEmail,
            'password': password,
            'grade': grade,
          },
          requireAuthToken: false,
        );
        final remoteUser = await _applyRemoteAuthPayload(data);
        await _saveRegisteredStudent(cleanEmail, password, remoteUser);
        return remoteUser;
      } on ApiServerException catch (e) {
        throw Exception(e.message);
      } on ApiNetworkException {
        // Fallback offline si el servidor no está disponible
      }
    }

    await Future.delayed(const Duration(milliseconds: 400));

    final newStudent = UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: cleanEmail,
      grade: grade,
      institution: 'Academia Panamá',
      level: 1,
      levelTitle: 'Historiador Inicial Nivel 1',
      deviceInUse: 'Dispositivo Estudiantil',
      avatarUrl: '',
      role: UserRole.student,
    );

    await _saveRegisteredStudent(cleanEmail, password, newStudent);
    _currentUser = newStudent;
    await _saveSession(_currentUser!);
    return _currentUser!;
  }

  /// Actualiza perfil de usuario localmente y sincroniza con PostgreSQL si hay sesión remota.
  void updateProfile({String? name, String? email, String? avatarUrl}) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        name: name,
        email: email,
        avatarUrl: avatarUrl,
      );
      _saveSession(_currentUser!);

      if (_api.isBackendAvailable && _api.hasToken) {
        _api.put('/api/users/me', body: {
          if (name != null) 'name': name,
          if (email != null) 'email': email,
          if (avatarUrl != null) 'avatarUrl': avatarUrl,
        }).catchError((_) => null);
      }
    }
  }

  /// Cierra la sesión activa en el backend (revocación) y elimina los datos locales.
  Future<void> signOut() async {
    if (_api.isBackendAvailable && _api.hasToken) {
      try {
        await _api.post('/api/auth/logout');
      } catch (_) {}
    }
    await _api.saveToken(null);

    await Future.delayed(const Duration(milliseconds: 150));
    _currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (_) {}
  }

  Future<UserModel> _applyRemoteAuthPayload(dynamic data) async {
    if (data is! Map<String, dynamic> || data['user'] is! Map<String, dynamic>) {
      throw Exception('Respuesta de autenticación inválida del servidor.');
    }
    final token = data['token'] as String?;
    if (token != null && token.isNotEmpty) {
      await _api.saveToken(token);
    }
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    _currentUser = user;
    _isSessionLoaded = true;
    await _saveSession(user);

    if (data['settings'] is Map<String, dynamic>) {
      await SettingsService()
          .applyRemoteSettings(data['settings'] as Map<String, dynamic>);
    }

    return user;
  }

  Future<void> _saveSession(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
    } catch (_) {}
  }

  Future<void> _saveRegisteredStudent(
    String email,
    String password,
    UserModel user,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final regJson = prefs.getString(_usersRegistryKey);
      Map<String, dynamic> registry = {};
      if (regJson != null && regJson.isNotEmpty) {
        registry = jsonDecode(regJson);
      }
      registry[email] = {
        'password': password,
        'user': user.toJson(),
      };
      await prefs.setString(_usersRegistryKey, jsonEncode(registry));
    } catch (_) {}
  }

  Future<UserModel?> _getRegisteredStudent(String email, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final regJson = prefs.getString(_usersRegistryKey);
      if (regJson == null || regJson.isEmpty) return null;
      final Map<String, dynamic> registry = jsonDecode(regJson);
      if (registry.containsKey(email)) {
        final data = registry[email];
        if (data['password'] == password) {
          return UserModel.fromJson(data['user'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }
}

class _CredentialAccount {
  final String password;
  final UserModel user;

  const _CredentialAccount({
    required this.password,
    required this.user,
  });
}
