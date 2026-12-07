import '../database/query_executor.dart';
import '../models/api_models.dart';

/// Repositorio SQL parametrizado para módulos, secciones, documentos históricos y fragmentos RAG.
class DocumentRepository {
  final DbExecutor _db;

  DocumentRepository(this._db);

  static const String _selectDocumentsJoined = '''
SELECT d.document_id, d.section_id, d.teacher_id, d.file_name, d.title,
       d.description, d.author, d.publication_status, d.file_path,
       d.storage_origin, d.file_type, d.file_size_bytes,
       d.is_static_asset, d.is_indexed, d.created_at,
       ms.module_id, ms.title AS section_title,
       m.title AS module_title,
       u.full_name AS teacher_name
FROM educational_documents d
INNER JOIN module_sections ms ON ms.section_id = d.section_id
INNER JOIN modules m ON m.module_id = ms.module_id
INNER JOIN users u ON u.user_id = d.teacher_id
''';

  Future<List<Map<String, dynamic>>> listModules() async {
    final rows = await _db.query(
      '''
      SELECT m.module_id, m.code, m.title, m.description, m.category,
             m.estimated_duration, m.estimated_size, m.banner_image_path,
             m.is_active, m.created_at,
             COUNT(d.document_id) FILTER (WHERE d.publication_status = 'published') AS published_document_count
      FROM modules m
      LEFT JOIN module_sections ms ON ms.module_id = m.module_id
      LEFT JOIN educational_documents d ON d.section_id = ms.section_id
      WHERE m.is_active = TRUE
      GROUP BY m.module_id
      ORDER BY m.code ASC
      ''',
    );
    return rows.map((r) {
      final c = r.columns;
      return {
        'id': c['module_id'],
        'code': c['code'],
        'title': c['title'],
        'description': c['description'],
        'category': c['category'],
        'duration': c['estimated_duration'],
        'size': c['estimated_size'],
        'bannerImageUrl': c['banner_image_path'],
        'documentCount': parsePgInt(c['published_document_count']),
        'isActive': parsePgBool(c['is_active'], true),
      };
    }).toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> listSectionsByModule(String moduleId) async {
    final rows = await _db.query(
      '''
      SELECT section_id, module_id, title, sort_order
      FROM module_sections
      WHERE module_id = @moduleId
      ORDER BY sort_order ASC, title ASC
      ''',
      parameters: {'moduleId': moduleId},
    );
    return rows
        .map((r) => {
              'id': r.columns['section_id'],
              'moduleId': r.columns['module_id'],
              'title': r.columns['title'],
              'sortOrder': parsePgInt(r.columns['sort_order'], 1),
            })
        .toList(growable: false);
  }

  Future<String> ensureSection({
    required String moduleId,
    required String sectionId,
    required String sectionTitle,
  }) async {
    final existing = await _db.query(
      '''
      SELECT section_id
      FROM module_sections
      WHERE module_id = @moduleId AND LOWER(TRIM(title)) = LOWER(TRIM(@title))
      LIMIT 1
      ''',
      parameters: {'moduleId': moduleId, 'title': sectionTitle},
    );
    if (existing.isNotEmpty) {
      return existing.first.columns['section_id'] as String;
    }

    await _db.execute(
      '''
      INSERT INTO module_sections (section_id, module_id, title, sort_order)
      VALUES (@sectionId, @moduleId, @title, 10)
      ON CONFLICT (section_id) DO NOTHING
      ''',
      parameters: {
        'sectionId': sectionId,
        'moduleId': moduleId,
        'title': sectionTitle.trim(),
      },
    );
    return sectionId;
  }

  Future<List<DocumentDto>> listDocuments({
    String? moduleId,
    String? sectionTitle,
    String? status,
    String? teacherId,
  }) async {
    final rows = await _db.query(
      '''
      $_selectDocumentsJoined
      WHERE (@moduleId::text IS NULL OR ms.module_id = @moduleId)
        AND (@sectionTitle::text IS NULL OR LOWER(TRIM(ms.title)) = LOWER(TRIM(@sectionTitle)))
        AND (@status::text IS NULL OR d.publication_status = @status)
        AND (@teacherId::text IS NULL OR d.teacher_id = @teacherId)
      ORDER BY d.created_at DESC
      ''',
      parameters: {
        'moduleId': moduleId,
        'sectionTitle': sectionTitle,
        'status': status,
        'teacherId': teacherId,
      },
    );
    return rows.map((r) => DocumentDto.fromRow(r.columns)).toList(growable: false);
  }

  Future<DocumentDto?> findDocumentById(String documentId) async {
    final rows = await _db.query(
      '$_selectDocumentsJoined WHERE d.document_id = @id LIMIT 1',
      parameters: {'id': documentId},
    );
    if (rows.isEmpty) return null;
    return DocumentDto.fromRow(rows.first.columns);
  }

  Future<DocumentDto> insertDocument({
    required String documentId,
    required String sectionId,
    required String teacherId,
    required String fileName,
    required String title,
    required String description,
    required String author,
    required String publicationStatus,
    required String filePath,
    required String storageOrigin,
    required String fileType,
    required int fileSizeBytes,
    required bool isStaticAsset,
    required bool isIndexed,
  }) async {
    await _db.execute(
      '''
      INSERT INTO educational_documents (
        document_id, section_id, teacher_id, file_name, title, description,
        author, publication_status, file_path, storage_origin, file_type,
        file_size_bytes, is_static_asset, is_indexed
      ) VALUES (
        @documentId, @sectionId, @teacherId, @fileName, @title, @description,
        @author, @status, @filePath, @storageOrigin, @fileType,
        @fileSizeBytes, @isStaticAsset, @isIndexed
      )
      ''',
      parameters: {
        'documentId': documentId,
        'sectionId': sectionId,
        'teacherId': teacherId,
        'fileName': fileName,
        'title': title,
        'description': description,
        'author': author,
        'status': publicationStatus,
        'filePath': filePath,
        'storageOrigin': storageOrigin,
        'fileType': fileType,
        'fileSizeBytes': fileSizeBytes,
        'isStaticAsset': isStaticAsset,
        'isIndexed': isIndexed,
      },
    );
    return (await findDocumentById(documentId))!;
  }

  Future<DocumentDto?> updateDocument({
    required String documentId,
    String? title,
    String? description,
    String? author,
    String? publicationStatus,
    bool? isIndexed,
  }) async {
    final affected = await _db.execute(
      '''
      UPDATE educational_documents
      SET title = COALESCE(@title, title),
          description = COALESCE(@description, description),
          author = COALESCE(@author, author),
          publication_status = COALESCE(@status, publication_status),
          is_indexed = COALESCE(@isIndexed, is_indexed),
          updated_at = CURRENT_TIMESTAMP
      WHERE document_id = @documentId
      ''',
      parameters: {
        'documentId': documentId,
        'title': title,
        'description': description,
        'author': author,
        'status': publicationStatus,
        'isIndexed': isIndexed,
      },
    );
    if (affected == 0) return null;
    return findDocumentById(documentId);
  }

  Future<bool> deleteDocument(String documentId) async {
    final affected = await _db.execute(
      'DELETE FROM educational_documents WHERE document_id = @documentId',
      parameters: {'documentId': documentId},
    );
    return affected > 0;
  }

  // ---- Fragmentos RAG (rag_document_chunks) ----

  Future<void> replaceDocumentChunks({
    required String documentId,
    required List<Map<String, dynamic>> chunks,
  }) async {
    await _db.runInTransaction((tx) async {
      await tx.execute(
        'DELETE FROM rag_document_chunks WHERE document_id = @documentId',
        parameters: {'documentId': documentId},
      );
      for (final chunk in chunks) {
        await tx.execute(
          '''
          INSERT INTO rag_document_chunks (
            chunk_id, document_id, section_title, page_number, chunk_index, chunk_text
          ) VALUES (
            @chunkId, @documentId, @sectionTitle, @pageNumber, @chunkIndex, @chunkText
          )
          ''',
          parameters: {
            'chunkId': chunk['id'],
            'documentId': documentId,
            'sectionTitle': chunk['sectionTitle'],
            'pageNumber': chunk['pageNumber'],
            'chunkIndex': chunk['chunkIndex'],
            'chunkText': chunk['text'],
          },
        );
      }
      await tx.execute(
        '''
        UPDATE educational_documents
        SET is_indexed = @indexed, updated_at = CURRENT_TIMESTAMP
        WHERE document_id = @documentId
        ''',
        parameters: {
          'documentId': documentId,
          'indexed': chunks.isNotEmpty,
        },
      );
    });
  }

  Future<List<Map<String, dynamic>>> searchPublishedChunks(String queryText,
      {int limit = 5}) async {
    final rows = await _db.query(
      '''
      SELECT c.chunk_id, c.document_id, d.title AS document_title,
             c.section_title, c.page_number, c.chunk_index, c.chunk_text,
             ts_rank(c.search_vector, plainto_tsquery('spanish', @query)) AS rank
      FROM rag_document_chunks c
      INNER JOIN educational_documents d ON d.document_id = c.document_id
      WHERE d.publication_status = 'published'
        AND c.search_vector @@ plainto_tsquery('spanish', @query)
      ORDER BY rank DESC
      LIMIT @limit
      ''',
      parameters: {'query': queryText, 'limit': limit},
    );
    return rows.map((r) => r.columns).toList(growable: false);
  }
}
