import 'package:shelf/shelf.dart';
import '../middleware/auth_middleware.dart';
import '../services/document_service.dart';
import '../utils/app_exception.dart';
import '../utils/http_responses.dart';
import '../utils/validators.dart';

/// Controlador HTTP para módulos, secciones, biblioteca documental y búsqueda RAG.
class DocumentController {
  final DocumentService _docService;

  DocumentController(this._docService);

  Future<Response> listModules(Request request) async {
    final modules = await _docService.listModules();
    return HttpResponses.ok(modules);
  }

  Future<Response> listSections(Request request, String moduleId) async {
    final sections = await _docService.listSections(moduleId);
    return HttpResponses.ok(sections);
  }

  Future<Response> listDocuments(Request request) async {
    final ctx = getAuthContext(request);
    final q = request.url.queryParameters;
    final docs = await _docService.listDocuments(
      actor: ctx,
      moduleId: q['moduleId'],
      sectionTitle: q['sectionTitle'],
      status: q['status'],
    );
    return HttpResponses.ok(docs.map((d) => d.toJson()).toList());
  }

  Future<Response> getDocument(Request request, String id) async {
    final ctx = getAuthContext(request);
    final doc = await _docService.getDocumentById(actor: ctx, documentId: id);
    return HttpResponses.ok(doc.toJson());
  }

  Future<Response> createDocument(Request request) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final created = await _docService.createDocument(actor: ctx, body: body);
    return HttpResponses.created(created.toJson());
  }

  Future<Response> updateDocument(Request request, String id) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final updated = await _docService.updateDocumentMetadata(
      actor: ctx,
      documentId: id,
      body: body,
    );
    return HttpResponses.ok(updated.toJson());
  }

  Future<Response> updateStatus(Request request, String id) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final status = Validators.requireNonEmptyString(body, 'status', maxLength: 20);
    final updated = await _docService.updateStatus(
      actor: ctx,
      documentId: id,
      newStatus: status,
    );
    return HttpResponses.ok(updated.toJson());
  }

  Future<Response> deleteDocument(Request request, String id) async {
    final ctx = getAuthContext(request);
    await _docService.deleteDocument(actor: ctx, documentId: id);
    return HttpResponses.ok({'deleted': true, 'id': id});
  }

  Future<Response> indexChunks(Request request, String id) async {
    final ctx = getAuthContext(request);
    final body = Validators.parseJsonObject(await request.readAsString());
    final rawChunks = body['chunks'];
    if (rawChunks is! List) {
      throw const ValidationException('El campo "chunks" debe ser una lista.');
    }
    final count = await _docService.indexChunksForDocument(
      actor: ctx,
      documentId: id,
      rawChunks: rawChunks,
    );
    return HttpResponses.ok({'documentId': id, 'indexedChunks': count});
  }

  Future<Response> searchRag(Request request) async {
    final q = request.url.queryParameters['q'] ?? '';
    final results = await _docService.searchRagChunks(q);
    return HttpResponses.ok(results);
  }
}
