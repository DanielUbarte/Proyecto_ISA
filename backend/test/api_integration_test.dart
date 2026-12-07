import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:panama_historica_backend/app_factory.dart';
import 'package:panama_historica_backend/config/env_config.dart';
import 'package:panama_historica_backend/database/query_executor.dart';
import 'package:panama_historica_backend/utils/password_hasher.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:test/test.dart';

/// Ejecutor SQL en memoria para pruebas HTTP integrales sin depender de red externa.
class FakeDbExecutor implements DbExecutor {
  final Map<String, Map<String, dynamic>> users = {};
  final Map<String, Map<String, dynamic>> studentProfiles = {};
  final Map<String, Map<String, dynamic>> teacherProfiles = {};
  final Map<String, Map<String, dynamic>> sessions = {};
  final Map<String, Map<String, dynamic>> settings = {};
  final Map<String, Map<String, dynamic>> modules = {};
  final Map<String, Map<String, dynamic>> sections = {};
  final Map<String, Map<String, dynamic>> documents = {};
  final Map<String, List<Map<String, dynamic>>> chunksByDoc = {};
  final Map<String, Map<String, dynamic>> evaluations = {};
  final Map<String, Map<String, dynamic>> results = {};
  final Map<String, Map<String, dynamic>> readingProgress = {};
  final Map<String, Map<String, dynamic>> moduleProgress = {};
  final List<Map<String, dynamic>> activities = [];

  FakeDbExecutor() {
    final teacherHash = PasswordHasher.hashPassword('12345678', iterations: 1500);
    final studentHash = PasswordHasher.hashPassword('12345678', iterations: 1500);

    users['doc_001'] = {
      'user_id': 'doc_001',
      'role_id': 'role_teacher',
      'role_code': 'teacher',
      'full_name': 'Prof. Alejandro Méndez',
      'email': 'profesor.historica@meduca.gob.pa',
      'password_hash': teacherHash,
      'institution': 'Instituto Nacional de Panamá',
      'avatar_url': '',
      'device_in_use': 'Dispositivo Docente Autorizado',
      'is_active': true,
    };
    teacherProfiles['doc_001'] = {
      'department': 'Departamento de Ciencias Sociales e Historia',
      'academic_title': 'Catedrático de Historia Republicana',
      'is_meduca_verified': true,
      'verified_at': DateTime.utc(2024, 1, 9),
    };

    users['usr_001'] = {
      'user_id': 'usr_001',
      'role_id': 'role_student',
      'role_code': 'student',
      'full_name': 'Ricardo Arias',
      'email': 'r.arias@academia.edu.pa',
      'password_hash': studentHash,
      'institution': 'Academia Panamá',
      'avatar_url': '',
      'device_in_use': 'Android',
      'is_active': true,
    };
    studentProfiles['usr_001'] = {
      'grade': '11° Grado',
      'section': 'Sección A',
      'academic_level': 15,
      'level_title': 'Historiador Nivel 15',
      'total_study_hours': 42.5,
      'tracking_status': 'Activo',
      'active_module_id': 'mod_contemporanea',
      'last_active_at': DateTime.utc(2026, 12, 6),
    };

    modules['mod_contemporanea'] = {
      'module_id': 'mod_contemporanea',
      'code': 'MÓDULO 01',
      'title': 'Panamá contemporánea',
      'description': 'Historia de Panamá',
      'category': 'Época Contemporánea',
      'estimated_duration': '4h 00m',
      'estimated_size': '36 MB',
      'banner_image_path': 'assets/modules/contemporanea/images/martires-panama.jpg',
      'is_active': true,
    };
    sections['sec_01'] = {
      'section_id': 'sec_01',
      'module_id': 'mod_contemporanea',
      'title': '9 de enero de 1964',
      'sort_order': 1,
    };
    documents['seed_doc_01'] = {
      'document_id': 'seed_doc_01',
      'section_id': 'sec_01',
      'teacher_id': 'doc_001',
      'file_name': 'PDF_9 ENERO 1964_WTRIBALDOS_2023.pdf',
      'title': 'El 9 de enero de 1964: lo que no me contaron',
      'description': 'Investigación histórica',
      'author': 'Wendy Tribaldos',
      'publication_status': 'published',
      'file_path': 'assets/modules/contemporanea/documents/PDF_9 ENERO 1964_WTRIBALDOS_2023.pdf',
      'storage_origin': 'app_asset',
      'file_type': 'pdf',
      'file_size_bytes': 24500000,
      'is_static_asset': true,
      'is_indexed': true,
      'created_at': DateTime.utc(2024, 1, 9),
    };
  }

  @override
  Future<bool> checkHealth() async => true;

  @override
  Future<void> close() async {}

  @override
  Future<T> runInTransaction<T>(Future<T> Function(DbExecutor tx) action) =>
      action(this);

  @override
  Future<List<QueryResultRow>> query(
    String sql, {
    Map<String, dynamic> parameters = const {},
  }) async {
    final s = sql.trim();

    if (s.contains('FROM users u') && s.contains('LOWER(u.email)')) {
      final email = (parameters['email'] as String).toLowerCase();
      final match = users.values.where((u) => (u['email'] as String).toLowerCase() == email);
      return match.map((u) => QueryResultRow(_enrichUser(u))).toList();
    }

    if (s.contains('FROM users u') && s.contains('WHERE u.user_id = @userId')) {
      final u = users[parameters['userId']];
      return u == null ? [] : [QueryResultRow(_enrichUser(u))];
    }

    if (s.contains('FROM role_permissions rp')) {
      final roleId = parameters['roleId'] as String;
      final codes = roleId == 'role_teacher'
          ? [
              'modules:read',
              'documents:write',
              'students:read_all',
              'evaluations:write',
              'reports:export',
            ]
          : ['modules:read', 'rag:query', 'progress:write_own', 'settings:write_own'];
      return codes.map((c) => QueryResultRow({'code': c})).toList();
    }

    if (s.contains('FROM user_sessions')) {
      final ses = sessions[parameters['sessionId']];
      if (ses != null &&
          ses['user_id'] == parameters['userId'] &&
          ses['token_hash'] == parameters['tokenHash'] &&
          ses['revoked_at'] == null &&
          (ses['expires_at'] as DateTime).isAfter(DateTime.now().toUtc())) {
        return [QueryResultRow({'session_id': ses['session_id']})];
      }
      return [];
    }

    if (s.contains('FROM user_settings')) {
      final st = settings[parameters['userId']];
      return st == null ? [] : [QueryResultRow(st)];
    }

    if (s.contains('FROM student_profiles sp')) {
      final targetId = parameters['studentId'] as String?;
      final rows = studentProfiles.entries
          .where((e) => targetId == null || e.key == targetId)
          .map((e) {
        final u = users[e.key]!;
        return QueryResultRow({
          ...u,
          ...e.value,
          'active_module_title': 'Panamá contemporánea',
          'active_module_progress': 0.75,
          'documents_read': readingProgress.values
              .where((r) => r['student_id'] == e.key && r['is_viewed'] == true)
              .length,
        });
      }).toList();
      return rows;
    }

    if (s.contains('FROM modules m')) {
      return modules.values
          .map((m) => QueryResultRow({...m, 'published_document_count': 1}))
          .toList();
    }

    if (s.contains('FROM module_sections') && s.contains('LOWER(TRIM(title))')) {
      final title = (parameters['title'] as String).toLowerCase().trim();
      final match = sections.values.where((sec) =>
          sec['module_id'] == parameters['moduleId'] &&
          (sec['title'] as String).toLowerCase().trim() == title);
      return match.map((e) => QueryResultRow(e)).toList();
    }

    if (s.contains('FROM module_sections')) {
      return sections.values
          .where((sec) => sec['module_id'] == parameters['moduleId'])
          .map((e) => QueryResultRow(e))
          .toList();
    }

    if (s.contains('FROM educational_documents d') && s.contains('WHERE d.document_id = @id')) {
      final doc = documents[parameters['id']];
      return doc == null ? [] : [QueryResultRow(_enrichDoc(doc))];
    }

    if (s.contains('FROM educational_documents d')) {
      final status = parameters['status'] as String?;
      return documents.values
          .where((d) => status == null || d['publication_status'] == status)
          .map((d) => QueryResultRow(_enrichDoc(d)))
          .toList();
    }

    if (s.contains('FROM academic_evaluations') && s.contains('LOWER(TRIM(activity_title))')) {
      final act = (parameters['activityTitle'] as String).toLowerCase().trim();
      final match = evaluations.values.where((e) =>
          e['section_id'] == parameters['sectionId'] &&
          (e['activity_title'] as String).toLowerCase().trim() == act);
      return match.map((e) => QueryResultRow(e)).toList();
    }

    if (s.contains('INSERT INTO evaluation_results')) {
      final evalId = parameters['evaluationId'] as String;
      final studentId = parameters['studentId'] as String;
      final existingKey = results.entries
          .where((e) =>
              e.value['evaluation_id'] == evalId &&
              e.value['student_id'] == studentId)
          .map((e) => e.key)
          .firstOrNull;
      final id = existingKey ?? parameters['resultId'] as String;
      results[id] = {
        'result_id': id,
        'evaluation_id': evalId,
        'student_id': studentId,
        'teacher_id': parameters['teacherId'],
        'score': parameters['score'],
        'observations': parameters['observations'],
        'evaluated_at': DateTime.now().toUtc(),
      };
      return [QueryResultRow({'result_id': id})];
    }

    if (s.contains('FROM evaluation_results er') && s.contains('WHERE er.result_id = @resultId')) {
      final res = results[parameters['resultId']];
      return res == null ? [] : [QueryResultRow(_enrichResult(res))];
    }

    if (s.contains('FROM evaluation_results er')) {
      final studentId = parameters['studentId'] as String?;
      return results.values
          .where((r) => studentId == null || r['student_id'] == studentId)
          .map((r) => QueryResultRow(_enrichResult(r)))
          .toList();
    }

    if (s.contains('INSERT INTO student_reading_progress')) {
      final key = '${parameters['studentId']}_${parameters['documentId']}';
      final row = {
        'reading_progress_id': parameters['id'],
        'student_id': parameters['studentId'],
        'document_id': parameters['documentId'],
        'is_viewed': parameters['isViewed'],
        'last_pdf_page': parameters['lastPdfPage'],
        'last_opened_at': DateTime.now().toUtc(),
      };
      readingProgress[key] = row;
      return [QueryResultRow(row)];
    }

    if (s.contains('FROM student_reading_progress srp')) {
      final studentId = parameters['studentId'] as String;
      return readingProgress.values
          .where((r) => r['student_id'] == studentId)
          .map((r) => QueryResultRow({
                ...r,
                'document_title':
                    documents[r['document_id']]?['title'] ?? 'Documento',
              }))
          .toList();
    }

    if (s.contains('INSERT INTO student_module_progress')) {
      final key = '${parameters['studentId']}_${parameters['moduleId']}';
      final row = {
        'module_progress_id': parameters['id'],
        'student_id': parameters['studentId'],
        'module_id': parameters['moduleId'],
        'completion_ratio': parameters['ratio'],
        'is_offline_downloaded': parameters['offline'],
        'updated_at': DateTime.now().toUtc(),
      };
      moduleProgress[key] = row;
      return [QueryResultRow(row)];
    }

    if (s.contains('FROM student_module_progress smp')) {
      return moduleProgress.values
          .where((r) => r['student_id'] == parameters['studentId'])
          .map((r) => QueryResultRow({
                ...r,
                'module_title': modules[r['module_id']]?['title'] ?? 'Módulo',
              }))
          .toList();
    }

    if (s.contains('INSERT INTO student_activities')) {
      final act = {
        'activity_id': parameters['id'],
        'student_id': parameters['studentId'],
        'module_id': parameters['moduleId'],
        'document_id': parameters['documentId'],
        'activity_type': parameters['activityType'],
        'title': parameters['title'],
        'detail_text': parameters['detailText'],
        'duration_minutes': parameters['durationMinutes'],
        'score_label': parameters['scoreLabel'],
        'occurred_at': DateTime.now().toUtc(),
      };
      activities.insert(0, act);
      return [QueryResultRow(act)];
    }

    if (s.contains('FROM student_activities')) {
      return activities
          .where((a) => a['student_id'] == parameters['studentId'])
          .map((a) => QueryResultRow(a))
          .toList();
    }

    return [];
  }

  @override
  Future<int> execute(
    String sql, {
    Map<String, dynamic> parameters = const {},
  }) async {
    final s = sql.trim();

    if (s.contains('INSERT INTO users')) {
      users[parameters['userId'] as String] = {
        'user_id': parameters['userId'],
        'role_id': 'role_student',
        'role_code': 'student',
        'full_name': parameters['fullName'],
        'email': (parameters['email'] as String).toLowerCase(),
        'password_hash': parameters['passwordHash'],
        'institution': parameters['institution'],
        'avatar_url': '',
        'device_in_use': parameters['deviceInUse'],
        'is_active': true,
      };
      return 1;
    }

    if (s.contains('INSERT INTO student_profiles')) {
      studentProfiles[parameters['studentId'] as String] = {
        'grade': parameters['grade'],
        'section': parameters['section'],
        'academic_level': 1,
        'level_title': 'Historiador Inicial Nivel 1',
        'total_study_hours': 0.0,
        'tracking_status': 'Activo',
        'active_module_id': 'mod_contemporanea',
        'last_active_at': DateTime.now().toUtc(),
      };
      return 1;
    }

    if (s.contains('INSERT INTO user_settings')) {
      final uid = parameters['userId'] as String;
      settings[uid] = {
        'user_id': uid,
        'notifications_enabled': parameters['notifications'] ?? true,
        'auto_download_wifi': parameters['autoWifi'] ?? true,
        'dark_mode': parameters['darkMode'] ?? false,
        'tts_enabled': parameters['ttsEnabled'] ?? true,
        'tts_voice': parameters['ttsVoice'] ?? 'Español panameño',
        'text_size': parameters['textSize'] ?? 'Normal',
        'updated_at': DateTime.now().toUtc(),
      };
      return 1;
    }

    if (s.contains('INSERT INTO user_sessions')) {
      sessions[parameters['sessionId'] as String] = {
        'session_id': parameters['sessionId'],
        'user_id': parameters['userId'],
        'token_hash': parameters['tokenHash'],
        'expires_at': parameters['expiresAt'],
        'revoked_at': null,
      };
      return 1;
    }

    if (s.contains('UPDATE user_sessions') && s.contains('revoked_at = CURRENT_TIMESTAMP')) {
      final ses = sessions[parameters['sessionId']];
      if (ses != null) ses['revoked_at'] = DateTime.now().toUtc();
      return 1;
    }

    if (s.contains('UPDATE users')) {
      final u = users[parameters['userId']];
      if (u == null) return 0;
      if (parameters['fullName'] != null) u['full_name'] = parameters['fullName'];
      if (parameters['email'] != null) u['email'] = (parameters['email'] as String).toLowerCase();
      if (parameters['avatarUrl'] != null) u['avatar_url'] = parameters['avatarUrl'];
      if (parameters['deviceInUse'] != null) u['device_in_use'] = parameters['deviceInUse'];
      return 1;
    }

    if (s.contains('INSERT INTO module_sections')) {
      sections.putIfAbsent(parameters['sectionId'] as String, () => {
        'section_id': parameters['sectionId'],
        'module_id': parameters['moduleId'],
        'title': parameters['title'],
        'sort_order': 10,
      });
      return 1;
    }

    if (s.contains('INSERT INTO educational_documents')) {
      documents[parameters['documentId'] as String] = {
        'document_id': parameters['documentId'],
        'section_id': parameters['sectionId'],
        'teacher_id': parameters['teacherId'],
        'file_name': parameters['fileName'],
        'title': parameters['title'],
        'description': parameters['description'],
        'author': parameters['author'],
        'publication_status': parameters['status'],
        'file_path': parameters['filePath'],
        'storage_origin': parameters['storageOrigin'],
        'file_type': parameters['fileType'],
        'file_size_bytes': parameters['fileSizeBytes'],
        'is_static_asset': parameters['isStaticAsset'],
        'is_indexed': parameters['isIndexed'],
        'created_at': DateTime.now().toUtc(),
      };
      return 1;
    }

    if (s.contains('UPDATE educational_documents') && s.contains('SET is_indexed')) {
      final doc = documents[parameters['documentId']];
      if (doc != null) doc['is_indexed'] = parameters['indexed'];
      return doc != null ? 1 : 0;
    }

    if (s.contains('UPDATE educational_documents')) {
      final doc = documents[parameters['documentId']];
      if (doc == null) return 0;
      if (parameters['title'] != null) doc['title'] = parameters['title'];
      if (parameters['description'] != null) doc['description'] = parameters['description'];
      if (parameters['author'] != null) doc['author'] = parameters['author'];
      if (parameters['status'] != null) doc['publication_status'] = parameters['status'];
      if (parameters['isIndexed'] != null) doc['is_indexed'] = parameters['isIndexed'];
      return 1;
    }

    if (s.contains('DELETE FROM educational_documents')) {
      return documents.remove(parameters['documentId']) != null ? 1 : 0;
    }

    if (s.contains('DELETE FROM rag_document_chunks')) {
      chunksByDoc.remove(parameters['documentId']);
      return 1;
    }

    if (s.contains('INSERT INTO rag_document_chunks')) {
      final docId = parameters['documentId'] as String;
      chunksByDoc.putIfAbsent(docId, () => []).add(parameters);
      return 1;
    }

    if (s.contains('INSERT INTO academic_evaluations')) {
      evaluations[parameters['evaluationId'] as String] = {
        'evaluation_id': parameters['evaluationId'],
        'section_id': parameters['sectionId'],
        'teacher_id': parameters['teacherId'],
        'activity_title': parameters['activityTitle'],
      };
      return 1;
    }

    if (s.contains('UPDATE evaluation_results')) {
      final r = results[parameters['resultId']];
      if (r == null) return 0;
      r['score'] = parameters['score'];
      r['observations'] = parameters['observations'];
      return 1;
    }

    if (s.contains('DELETE FROM evaluation_results')) {
      return results.remove(parameters['resultId']) != null ? 1 : 0;
    }

    return 0;
  }

  Map<String, dynamic> _enrichUser(Map<String, dynamic> u) {
    final uid = u['user_id'] as String;
    final sp = studentProfiles[uid] ?? const {};
    final tp = teacherProfiles[uid] ?? const {};
    return {...u, ...sp, ...tp};
  }

  Map<String, dynamic> _enrichDoc(Map<String, dynamic> d) {
    final sec = sections[d['section_id']] ?? const {'module_id': 'mod_contemporanea', 'title': '9 de enero de 1964'};
    final mod = modules[sec['module_id']] ?? const {'title': 'Panamá contemporánea'};
    final teacher = users[d['teacher_id']] ?? const {'full_name': 'Prof. Alejandro Méndez'};
    return {
      ...d,
      'module_id': sec['module_id'],
      'section_title': sec['title'],
      'module_title': mod['title'],
      'teacher_name': teacher['full_name'],
    };
  }

  Map<String, dynamic> _enrichResult(Map<String, dynamic> r) {
    final eval = evaluations[r['evaluation_id']]!;
    final sec = sections[eval['section_id']] ?? const {'module_id': 'mod_contemporanea', 'title': '9 de enero de 1964'};
    final mod = modules[sec['module_id']] ?? const {'title': 'Panamá contemporánea'};
    final st = users[r['student_id']]!;
    final sp = studentProfiles[r['student_id']]!;
    final tc = users[r['teacher_id']]!;
    return {
      ...r,
      'section_id': eval['section_id'],
      'activity_title': eval['activity_title'],
      'module_id': sec['module_id'],
      'section_title': sec['title'],
      'module_title': mod['title'],
      'student_name': st['full_name'],
      'student_grade': sp['grade'],
      'teacher_name': tc['full_name'],
    };
  }
}

void main() {
  late FakeDbExecutor fakeDb;
  late HttpServer server;
  late String baseUrl;

  setUp(() async {
    fakeDb = FakeDbExecutor();
    final config = EnvConfig.load(overrides: {
      'DB_PORT': '5433',
      'JWT_SECRET': 'test_jwt_secret_panama_historica_min_32_bytes_ok',
    });
    final handler = createBackendApplication(
      db: fakeDb,
      config: config,
      includeRequestLogs: false,
    );
    server = await shelf_io.serve(handler, '127.0.0.1', 0);
    baseUrl = 'http://127.0.0.1:${server.port}';
  });

  tearDown(() async {
    await server.close(force: true);
  });

  test('Health endpoint reporta estado operativo y conexión DB', () async {
    final res = await http.get(Uri.parse('$baseUrl/api/health'));
    expect(res.statusCode, 200);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    expect(body['ok'], isTrue);
    expect(body['data']['databaseConnected'], isTrue);
  });

  test('Protección de rutas: rechaza solicitudes sin token Bearer (401)', () async {
    final res = await http.get(Uri.parse('$baseUrl/api/documents'));
    expect(res.statusCode, 401);
  });

  test('RBAC: Docente puede crear/publicar documentos y calificaciones; Estudiante solo lectura propia', () async {
    // 1. Login docente
    final teacherLogin = await http.post(
      Uri.parse('$baseUrl/api/auth/teacher/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': 'profesor.historica@meduca.gob.pa',
        'password': '12345678',
      }),
    );
    expect(teacherLogin.statusCode, 200);
    final teacherToken = jsonDecode(teacherLogin.body)['data']['token'] as String;

    // 2. Registro de estudiante (siempre rol student)
    final studentReg = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': 'Ana Morales',
        'email': 'ana.morales@academia.edu.pa',
        'password': 'PasswordSeguro123',
        'grade': '11° Grado',
      }),
    );
    expect(studentReg.statusCode, 201);
    final regData = jsonDecode(studentReg.body)['data'] as Map<String, dynamic>;
    final studentToken = regData['token'] as String;
    final studentId = regData['user']['id'] as String;
    expect(regData['user']['role'], 'student');

    // 3. Estudiante intenta entrar por login docente -> 403 Forbidden
    final forbiddenLogin = await http.post(
      Uri.parse('$baseUrl/api/auth/teacher/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': 'ana.morales@academia.edu.pa',
        'password': 'PasswordSeguro123',
      }),
    );
    expect(forbiddenLogin.statusCode, 403);

    // 4. Estudiante intenta crear documento o ver listado de alumnos -> 403 Forbidden
    final studentDocAttempt = await http.post(
      Uri.parse('$baseUrl/api/documents'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $studentToken',
      },
      body: jsonEncode({'title': 'Hack'}),
    );
    expect(studentDocAttempt.statusCode, 403);

    final studentListAttempt = await http.get(
      Uri.parse('$baseUrl/api/students'),
      headers: {'Authorization': 'Bearer $studentToken'},
    );
    expect(studentListAttempt.statusCode, 403);

    // 5. Docente crea documento en borrador -> estudiante NO lo ve hasta publicar
    final createDoc = await http.post(
      Uri.parse('$baseUrl/api/documents'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $teacherToken',
      },
      body: jsonEncode({
        'title': 'Tratados Torrijos-Carter Comentados',
        'author': 'Cancillería de Panamá',
        'description': 'Documento de prueba',
        'moduleId': 'mod_contemporanea',
        'sectionTitle': 'Tratados Torrijos-Carter de 1977',
        'fileName': 'tratados_1977.pdf',
        'filePath': '/tmp/tratados_1977.pdf',
        'fileSizeBytes': 102400,
        'status': 'draft',
      }),
    );
    expect(createDoc.statusCode, 201);
    final newDocId = jsonDecode(createDoc.body)['data']['id'] as String;

    var studentDocs = await http.get(
      Uri.parse('$baseUrl/api/documents'),
      headers: {'Authorization': 'Bearer $studentToken'},
    );
    var docIds = (jsonDecode(studentDocs.body)['data'] as List).map((e) => e['id']).toList();
    expect(docIds, isNot(contains(newDocId)));

    // Publicar documento -> ahora estudiante SÍ lo ve
    final publishRes = await http.patch(
      Uri.parse('$baseUrl/api/documents/$newDocId/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $teacherToken',
      },
      body: jsonEncode({'status': 'published'}),
    );
    expect(publishRes.statusCode, 200);

    studentDocs = await http.get(
      Uri.parse('$baseUrl/api/documents'),
      headers: {'Authorization': 'Bearer $studentToken'},
    );
    docIds = (jsonDecode(studentDocs.body)['data'] as List).map((e) => e['id']).toList();
    expect(docIds, contains(newDocId));

    // 6. CRUD completo de resultados académicos
    final createEval = await http.post(
      Uri.parse('$baseUrl/api/results'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $teacherToken',
      },
      body: jsonEncode({
        'studentId': studentId,
        'moduleId': 'mod_contemporanea',
        'sectionTitle': '9 de enero de 1964',
        'activityTitle': 'Quiz API Test',
        'score': 92.5,
        'observations': 'Buen dominio',
      }),
    );
    expect(createEval.statusCode, 201);
    final resultId = jsonDecode(createEval.body)['data']['id'] as String;

    // Estudiante consulta sus propios resultados
    final studentResults = await http.get(
      Uri.parse('$baseUrl/api/results'),
      headers: {'Authorization': 'Bearer $studentToken'},
    );
    expect(studentResults.statusCode, 200);
    expect((jsonDecode(studentResults.body)['data'] as List).length, 1);

    // Docente actualiza y elimina el resultado
    final updateEval = await http.put(
      Uri.parse('$baseUrl/api/results/$resultId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $teacherToken',
      },
      body: jsonEncode({'score': 96.0, 'observations': 'Excelente corrección'}),
    );
    expect(updateEval.statusCode, 200);
    expect(jsonDecode(updateEval.body)['data']['score'], 96.0);

    final deleteEval = await http.delete(
      Uri.parse('$baseUrl/api/results/$resultId'),
      headers: {'Authorization': 'Bearer $teacherToken'},
    );
    expect(deleteEval.statusCode, 200);

    // 7. Progreso de lectura y configuraciones
    final putReading = await http.put(
      Uri.parse('$baseUrl/api/progress/reading'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $studentToken',
      },
      body: jsonEncode({
        'documentId': 'seed_doc_01',
        'isViewed': true,
        'lastPdfPage': 14,
      }),
    );
    expect(putReading.statusCode, 200);
    expect(jsonDecode(putReading.body)['data']['lastPdfPage'], 14);

    final putSettings = await http.put(
      Uri.parse('$baseUrl/api/settings'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $studentToken',
      },
      body: jsonEncode({'darkMode': true, 'textSize': 'A+'}),
    );
    expect(putSettings.statusCode, 200);
    expect(jsonDecode(putSettings.body)['data']['darkMode'], isTrue);

    // 8. Cierre de sesión revoca el token inmediatamente
    final logoutRes = await http.post(
      Uri.parse('$baseUrl/api/auth/logout'),
      headers: {'Authorization': 'Bearer $studentToken'},
    );
    expect(logoutRes.statusCode, 200);

    final afterLogout = await http.get(
      Uri.parse('$baseUrl/api/settings'),
      headers: {'Authorization': 'Bearer $studentToken'},
    );
    expect(afterLogout.statusCode, 401);
  });
}
