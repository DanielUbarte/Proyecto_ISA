import 'dart:math';
import '../models/api_models.dart';
import '../models/auth_context.dart';
import '../repositories/document_repository.dart';
import '../utils/app_exception.dart';
import '../utils/validators.dart';

/// Servicio de gestión documental educativa, módulos curriculares y fragmentos RAG.
class DocumentService {
  final DocumentRepository _docRepo;

  DocumentService(this._docRepo);

  Future<List<Map<String, dynamic>>> listModules() => _docRepo.listModules();

  Future<List<Map<String, dynamic>>> listSections(String moduleId) =>
      _docRepo.listSectionsByModule(moduleId);

  Future<List<DocumentDto>> listDocuments({
    required AuthContext actor,
    String? moduleId,
    String? sectionTitle,
    String? status,
  }) async {
    // Los estudiantes únicamente pueden visualizar documentos publicados.
    final effectiveStatus = actor.isTeacher ? status : 'published';
    return _docRepo.listDocuments(
      moduleId: moduleId,
      sectionTitle: sectionTitle,
      status: effectiveStatus,
    );
  }

  Future<DocumentDto> getDocumentById({
    required AuthContext actor,
    required String documentId,
  }) async {
    final doc = await _docRepo.findDocumentById(documentId);
    if (doc == null) {
      throw const NotFoundException('Documento no encontrado.');
    }
    if (!actor.isTeacher && doc.status != 'published') {
      throw const ForbiddenException(
          'Este documento aún no ha sido publicado para consulta estudiantil.');
    }
    return doc;
  }

  Future<DocumentDto> createDocument({
    required AuthContext actor,
    required Map<String, dynamic> body,
  }) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Solo los docentes autorizados pueden incorporar documentos históricos.');
    }

    final title =
        Validators.requireNonEmptyString(body, 'title', label: 'título', maxLength: 220);
    final author =
        Validators.requireNonEmptyString(body, 'author', label: 'autor', maxLength: 200);
    final description =
        Validators.optionalString(body, 'description', maxLength: 3000);
    final moduleId = Validators.requireNonEmptyString(body, 'moduleId',
        label: 'módulo histórico', maxLength: 64);
    final sectionTitle = Validators.requireNonEmptyString(body, 'sectionTitle',
        label: 'sección temática', maxLength: 180);
    final fileName = Validators.requireNonEmptyString(body, 'fileName',
        label: 'nombre de archivo', maxLength: 255);
    final filePath = Validators.requireNonEmptyString(body, 'filePath',
        label: 'ruta del archivo', maxLength: 1000);
    final fileSizeBytes = Validators.requirePositiveInt(
      body,
      'fileSizeBytes',
      min: 1,
      max: Validators.maxDocumentBytes,
    );

    final ext = Validators.extractExtension(fileName);
    if (!Validators.allowedDocExtensions.contains(ext)) {
      throw ValidationException(
        'Formato incompatible ($ext). Solo se admiten PDF e imágenes (JPG, PNG, JFIF, WEBP).',
      );
    }

    final fileType = ext == 'pdf' ? 'pdf' : 'image';
    final status =
        Validators.optionalString(body, 'status', defaultValue: 'draft');
    if (!Validators.allowedDocStatuses.contains(status)) {
      throw const ValidationException(
          'Estado de publicación inválido (draft, published o archived).');
    }

    final storageOrigin = Validators.optionalString(
      body,
      'storageOrigin',
      defaultValue: filePath.startsWith('assets/') ? 'app_asset' : 'device_local',
    );
    if (!{'app_asset', 'device_local', 'server_storage'}
        .contains(storageOrigin)) {
      throw const ValidationException('Origen de almacenamiento inválido.');
    }

    final sectionId = await _docRepo.ensureSection(
      moduleId: moduleId,
      sectionId: Validators.slugSectionId(sectionTitle),
      sectionTitle: sectionTitle,
    );

    final docId = _generateDocId();
    final created = await _docRepo.insertDocument(
      documentId: docId,
      sectionId: sectionId,
      teacherId: actor.userId,
      fileName: fileName,
      title: title,
      description: description,
      author: author,
      publicationStatus: status,
      filePath: filePath,
      storageOrigin: storageOrigin,
      fileType: fileType,
      fileSizeBytes: fileSizeBytes,
      isStaticAsset: filePath.startsWith('assets/'),
      isIndexed: false,
    );

    // Si envía chunks textuales iniciales al publicar, guardarlos en rag_document_chunks
    if (status == 'published' && body['chunks'] is List) {
      final rawChunks = body['chunks'] as List;
      await indexChunksForDocument(
        actor: actor,
        documentId: created.id,
        rawChunks: rawChunks,
      );
      return (await _docRepo.findDocumentById(created.id))!;
    }

    return created;
  }

  Future<DocumentDto> updateStatus({
    required AuthContext actor,
    required String documentId,
    required String newStatus,
  }) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Solo los docentes autorizados pueden cambiar el estado de publicación.');
    }
    if (!Validators.allowedDocStatuses.contains(newStatus)) {
      throw const ValidationException(
          'Estado de publicación inválido (draft, published o archived).');
    }

    final updated = await _docRepo.updateDocument(
      documentId: documentId,
      publicationStatus: newStatus,
      isIndexed: newStatus == 'published' ? null : false,
    );
    if (updated == null) {
      throw const NotFoundException('Documento no encontrado.');
    }
    if (newStatus != 'published') {
      await _docRepo.replaceDocumentChunks(documentId: documentId, chunks: []);
    }
    return (await _docRepo.findDocumentById(documentId))!;
  }

  Future<DocumentDto> updateDocumentMetadata({
    required AuthContext actor,
    required String documentId,
    required Map<String, dynamic> body,
  }) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Solo los docentes pueden actualizar documentos.');
    }
    final status = body.containsKey('status')
        ? Validators.requireNonEmptyString(body, 'status')
        : null;
    if (status != null && !Validators.allowedDocStatuses.contains(status)) {
      throw const ValidationException('Estado de publicación inválido.');
    }

    final updated = await _docRepo.updateDocument(
      documentId: documentId,
      title: body.containsKey('title')
          ? Validators.requireNonEmptyString(body, 'title', maxLength: 220)
          : null,
      description: body.containsKey('description')
          ? Validators.optionalString(body, 'description', maxLength: 3000)
          : null,
      author: body.containsKey('author')
          ? Validators.requireNonEmptyString(body, 'author', maxLength: 200)
          : null,
      publicationStatus: status,
    );
    if (updated == null) {
      throw const NotFoundException('Documento no encontrado.');
    }
    return updated;
  }

  Future<void> deleteDocument({
    required AuthContext actor,
    required String documentId,
  }) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Solo los docentes autorizados pueden eliminar documentos.');
    }
    final existing = await _docRepo.findDocumentById(documentId);
    if (existing == null) {
      throw const NotFoundException('Documento no encontrado.');
    }
    if (existing.isStaticAsset) {
      throw const ForbiddenException(
        'No se permite eliminar de forma destructiva los documentos históricos curriculares base de la aplicación.',
      );
    }
    await _docRepo.deleteDocument(documentId);
  }

  Future<int> indexChunksForDocument({
    required AuthContext actor,
    required String documentId,
    required List<dynamic> rawChunks,
  }) async {
    if (!actor.isTeacher) {
      throw const ForbiddenException(
          'Solo los docentes autorizados pueden indexar contenido documental.');
    }
    final doc = await _docRepo.findDocumentById(documentId);
    if (doc == null) {
      throw const NotFoundException('Documento no encontrado.');
    }

    final sanitized = <Map<String, dynamic>>[];
    for (var i = 0; i < rawChunks.length; i++) {
      final item = rawChunks[i];
      if (item is! Map<String, dynamic>) {
        throw const ValidationException('Cada fragmento RAG debe ser un objeto JSON.');
      }
      final text = Validators.requireNonEmptyString(item, 'text', maxLength: 8000);
      final section = Validators.optionalString(
        item,
        'sectionTitle',
        defaultValue: doc.sectionTitle,
        maxLength: 180,
      );
      final page = item['pageNumber'] is int && (item['pageNumber'] as int) >= 1
          ? item['pageNumber'] as int
          : 1;
      sanitized.add({
        'id': '${documentId}_p${page}_c${i + 1}',
        'sectionTitle': section,
        'pageNumber': page,
        'chunkIndex': i + 1,
        'text': text,
      });
    }

    await _docRepo.replaceDocumentChunks(
      documentId: documentId,
      chunks: sanitized,
    );
    return sanitized.length;
  }

  Future<List<Map<String, dynamic>>> searchRagChunks(String queryText) async {
    final clean = queryText.trim();
    if (clean.length < 2) {
      throw const ValidationException(
          'La consulta de búsqueda debe tener al menos 2 caracteres.');
    }
    return _docRepo.searchPublishedChunks(clean);
  }

  static String _generateDocId() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final r = Random.secure().nextInt(9999).toString().padLeft(4, '0');
    return 'doc_${ts}_$r';
  }
}
