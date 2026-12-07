import 'package:shelf/shelf.dart';
import '../middleware/auth_middleware.dart';
import '../services/progress_service.dart';
import '../utils/http_responses.dart';
import '../utils/validators.dart';

/// Controlador HTTP para progreso de lectura, módulos offline y bitácora de actividades.
class ProgressController {
  final ProgressService _progressService;

  ProgressController(this._progressService);

  Future<Response> getReadingProgress(Request request) async {
    final ctx = getAuthContext(request);
    final list = await _progressService.getReadingProgress(
      actor: ctx,
      studentId: request.url.queryParameters['studentId'],
    );
    return HttpResponses.ok(list);
  }

  Future<Response> upsertReadingProgress(Request request) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final saved = await _progressService.upsertReadingProgress(
      actor: ctx,
      body: body,
    );
    return HttpResponses.ok(saved);
  }

  Future<Response> getModuleProgress(Request request) async {
    final ctx = getAuthContext(request);
    final list = await _progressService.getModuleProgress(
      actor: ctx,
      studentId: request.url.queryParameters['studentId'],
    );
    return HttpResponses.ok(list);
  }

  Future<Response> upsertModuleProgress(
      Request request, String moduleId) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final saved = await _progressService.upsertModuleProgress(
      actor: ctx,
      moduleId: moduleId,
      body: body,
    );
    return HttpResponses.ok(saved);
  }

  Future<Response> listActivities(Request request) async {
    final ctx = getAuthContext(request);
    final list = await _progressService.listActivities(
      actor: ctx,
      studentId: request.url.queryParameters['studentId'],
    );
    return HttpResponses.ok(list);
  }

  Future<Response> recordActivity(Request request) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final saved = await _progressService.recordActivity(
      actor: ctx,
      body: body,
    );
    return HttpResponses.created(saved);
  }
}
