import 'package:shelf/shelf.dart';
import '../middleware/auth_middleware.dart';
import '../services/evaluation_service.dart';
import '../utils/http_responses.dart';
import '../utils/validators.dart';

/// Controlador HTTP para evaluaciones académicas, calificaciones y analíticas.
class EvaluationController {
  final EvaluationService _evalService;

  EvaluationController(this._evalService);

  Future<Response> listEvaluations(Request request) async {
    final moduleId = request.url.queryParameters['moduleId'];
    final list = await _evalService.listAcademicEvaluations(moduleId: moduleId);
    return HttpResponses.ok(list);
  }

  Future<Response> listResults(Request request) async {
    final ctx = getAuthContext(request);
    final q = request.url.queryParameters;
    final list = await _evalService.listResults(
      actor: ctx,
      studentId: q['studentId'],
      moduleId: q['moduleId'],
      sectionTitle: q['sectionTitle'],
      grade: q['grade'],
    );
    return HttpResponses.ok(list.map((r) => r.toJson()).toList());
  }

  Future<Response> analytics(Request request) async {
    final ctx = getAuthContext(request);
    final q = request.url.queryParameters;
    final stats = await _evalService.getAnalytics(
      actor: ctx,
      studentId: q['studentId'],
      moduleId: q['moduleId'],
    );
    return HttpResponses.ok(stats);
  }

  Future<Response> saveResult(Request request) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final saved = await _evalService.saveResult(actor: ctx, body: body);
    return HttpResponses.created(saved.toJson());
  }

  Future<Response> updateResult(Request request, String id) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final updated = await _evalService.updateResult(
      actor: ctx,
      resultId: id,
      body: body,
    );
    return HttpResponses.ok(updated.toJson());
  }

  Future<Response> deleteResult(Request request, String id) async {
    final ctx = getAuthContext(request);
    await _evalService.deleteResult(actor: ctx, resultId: id);
    return HttpResponses.ok({'deleted': true, 'id': id});
  }
}
