import 'package:shelf/shelf.dart';
import '../middleware/auth_middleware.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../utils/http_responses.dart';
import '../utils/validators.dart';

/// Controlador HTTP para autenticación, registro y ciclo de sesiones.
class AuthController {
  final AuthService _authService;
  final UserService _userService;

  AuthController(this._authService, this._userService);

  Future<Response> login(Request request) async {
    final body = Validators.parseJsonObject(await request.readAsString());
    final email = Validators.requireValidEmail(body);
    final password = Validators.requirePassword(body);
    final deviceInfo =
        request.headers['x-device-info'] ?? Validators.optionalString(body, 'deviceInfo', defaultValue: 'Dispositivo móvil');

    final result = await _authService.login(
      email: email,
      password: password,
      deviceInfo: deviceInfo,
    );
    return HttpResponses.ok(result);
  }

  Future<Response> loginTeacher(Request request) async {
    final body = Validators.parseJsonObject(await request.readAsString());
    final email = Validators.requireValidEmail(body);
    final password = Validators.requirePassword(body);
    final deviceInfo =
        request.headers['x-device-info'] ?? Validators.optionalString(body, 'deviceInfo', defaultValue: 'Dispositivo Docente');

    final result = await _authService.loginTeacher(
      email: email,
      password: password,
      deviceInfo: deviceInfo,
    );
    return HttpResponses.ok(result);
  }

  Future<Response> register(Request request) async {
    final body = Validators.parseJsonObject(await request.readAsString());
    final name = Validators.requireNonEmptyString(body, 'name',
        label: 'nombre completo', maxLength: 150);
    final email = Validators.requireValidEmail(body);
    final password = Validators.requirePassword(body);
    final grade = Validators.optionalString(body, 'grade',
        defaultValue: '11° Grado', maxLength: 40);
    final section = Validators.optionalString(body, 'section',
        defaultValue: 'Sección A', maxLength: 40);
    final institution = Validators.optionalString(body, 'institution',
        defaultValue: 'Academia Panamá', maxLength: 180);
    final deviceInfo =
        request.headers['x-device-info'] ?? Validators.optionalString(body, 'deviceInfo', defaultValue: 'Dispositivo Estudiantil');

    final result = await _authService.registerStudent(
      name: name,
      email: email,
      password: password,
      grade: grade.isEmpty ? '11° Grado' : grade,
      section: section.isEmpty ? 'Sección A' : section,
      institution: institution.isEmpty ? 'Academia Panamá' : institution,
      deviceInfo: deviceInfo,
    );
    return HttpResponses.created(result);
  }

  Future<Response> logout(Request request) async {
    final ctx = getAuthContext(request);
    await _authService.logout(ctx.sessionId);
    return HttpResponses.ok({'message': 'Sesión cerrada correctamente.'});
  }

  Future<Response> me(Request request) async {
    final ctx = getAuthContext(request);
    final user = await _userService.getProfile(ctx.userId);
    final settings = await _userService.getSettings(ctx.userId);
    return HttpResponses.ok({
      'user': user.toJson(),
      'permissions': ctx.permissions.toList(),
      'settings': settings,
    });
  }
}
