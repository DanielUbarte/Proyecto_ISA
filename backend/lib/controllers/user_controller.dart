import 'package:shelf/shelf.dart';
import '../middleware/auth_middleware.dart';
import '../services/user_service.dart';
import '../utils/http_responses.dart';
import '../utils/validators.dart';

/// Controlador HTTP para usuarios, perfiles, estudiantes, docentes y configuraciones.
class UserController {
  final UserService _userService;

  UserController(this._userService);

  Future<Response> getMyProfile(Request request) async {
    final ctx = getAuthContext(request);
    final user = await _userService.getProfile(ctx.userId);
    return HttpResponses.ok(user.toJson());
  }

  Future<Response> updateMyProfile(Request request) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());

    final fullName = body.containsKey('name')
        ? Validators.requireNonEmptyString(body, 'name', maxLength: 150)
        : null;
    final email = body.containsKey('email')
        ? Validators.requireValidEmail(body)
        : null;
    final avatarUrl = body.containsKey('avatarUrl')
        ? Validators.optionalString(body, 'avatarUrl', maxLength: 500)
        : null;
    final deviceInUse = body.containsKey('deviceInUse')
        ? Validators.optionalString(body, 'deviceInUse', maxLength: 150)
        : null;

    final updated = await _userService.updateProfile(
      actor: ctx,
      targetUserId: ctx.userId,
      fullName: fullName,
      email: email,
      avatarUrl: avatarUrl,
      deviceInUse: deviceInUse,
    );
    return HttpResponses.ok(updated.toJson());
  }

  Future<Response> listStudents(Request request) async {
    final ctx = getAuthContext(request);
    final q = request.url.queryParameters;
    final students = await _userService.listStudents(
      actor: ctx,
      grade: q['grade'],
      status: q['status'],
    );
    return HttpResponses.ok(students);
  }

  Future<Response> getStudentDetail(Request request, String studentId) async {
    final ctx = getAuthContext(request);
    final detail = await _userService.getStudentDetail(
      actor: ctx,
      studentId: studentId,
    );
    return HttpResponses.ok(detail);
  }

  Future<Response> listTeachers(Request request) async {
    final ctx = getAuthContext(request);
    final teachers = await _userService.listTeachers(ctx);
    return HttpResponses.ok(teachers);
  }

  Future<Response> getSettings(Request request) async {
    final ctx = getAuthContext(request);
    final settings = await _userService.getSettings(ctx.userId);
    return HttpResponses.ok(settings);
  }

  Future<Response> updateSettings(Request request) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final updated = await _userService.updateSettings(
      userId: ctx.userId,
      body: body,
    );
    return HttpResponses.ok(updated);
  }
}
