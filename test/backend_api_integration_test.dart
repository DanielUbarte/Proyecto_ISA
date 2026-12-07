import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panama_historica/models/document_model.dart';
import 'package:panama_historica/services/api/api_client.dart';
import 'package:panama_historica/services/api/api_config.dart';
import 'package:panama_historica/services/auth_service.dart';
import 'package:panama_historica/services/document_storage_service.dart';
import 'package:panama_historica/services/evaluation_storage_service.dart';
import 'package:panama_historica/services/progress_service.dart';
import 'package:panama_historica/services/settings_service.dart';
import 'package:panama_historica/services/student_tracking_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ApiConfig.setOverrideForTesting('http://127.0.0.1:8080');
    ApiClient().resetForTesting();
    DocumentStorageService().resetForTesting();
    EvaluationStorageService().resetForTesting();
    await AuthService().signOut();
  });

  tearDown(() async {
    ApiConfig.setOverrideForTesting(null);
    ApiClient().resetForTesting();
    DocumentStorageService().resetForTesting();
    EvaluationStorageService().resetForTesting();
  });

  group('Integración Flutter -> Backend REST (HTTP)', () {
    test('AuthService autentica docente vía HTTP, guarda token Bearer y revoca en signOut', () async {
      var logoutCalled = false;

      ApiClient().setHttpClientForTesting(MockClient((req) async {
        if (req.url.path == '/api/auth/teacher/login') {
          return http.Response(
            jsonEncode({
              'ok': true,
              'data': {
                'token': 'jwt.token.docente',
                'user': {
                  'id': 'doc_001',
                  'name': 'Prof. Alejandro Méndez',
                  'email': 'profesor.historica@meduca.gob.pa',
                  'role': 'teacher',
                  'grade': 'Departamento de Historia',
                  'institution': 'Instituto Nacional de Panamá',
                  'level': 30,
                  'levelTitle': 'Catedrático',
                  'deviceInUse': 'Android',
                  'avatarUrl': '',
                },
                'settings': {
                  'notificationsEnabled': true,
                  'autoDownloadWifi': false,
                  'darkMode': true,
                  'ttsEnabled': true,
                  'ttsVoice': 'Español panameño',
                  'textSize': 'A+',
                },
              },
            }),
            200,
          );
        }
        if (req.url.path == '/api/auth/logout') {
          expect(req.headers['Authorization'], 'Bearer jwt.token.docente');
          logoutCalled = true;
          return http.Response(jsonEncode({'ok': true, 'data': {}}), 200);
        }
        return http.Response('Not found', 404);
      }));

      final user = await AuthService().signInTeacher(
        email: 'profesor.historica@meduca.gob.pa',
        password: 'Password123',
      );

      expect(user.isTeacher, isTrue);
      expect(ApiClient().authToken, 'jwt.token.docente');
      expect(SettingsService().current.darkMode, isTrue);

      await AuthService().signOut();
      expect(logoutCalled, isTrue);
      expect(ApiClient().authToken, isNull);
    });

    test('AuthService propaga error 403 del servidor sin permitir acceso indebido', () async {
      ApiClient().setHttpClientForTesting(MockClient((req) async {
        return http.Response(
          jsonEncode({
            'ok': false,
            'error': {
              'code': 'FORBIDDEN',
              'message': 'Acceso denegado: cuenta de estudiante.',
            },
          }),
          403,
        );
      }));

      expect(
        () => AuthService().signInTeacher(
          email: 'estudiante@academia.edu.pa',
          password: 'Password123',
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'msg',
            contains('Acceso denegado'),
          ),
        ),
      );
    });

    test('AuthService conserva respaldo offline ante SocketException', () async {
      ApiClient().setHttpClientForTesting(MockClient((req) async {
        throw const SocketException('Connection refused');
      }));

      final user = await AuthService().signIn(
        email: 'profesor.historica@meduca.gob.pa',
        password: '12345678',
      );

      expect(user.isTeacher, isTrue);
      expect(user.email, 'profesor.historica@meduca.gob.pa');
    });

    test('Documentos, Evaluaciones, Seguimiento y Progreso consumen API HTTP', () async {
      await ApiClient().saveToken('jwt.token.teacher');
      final recordedCalls = <String>[];

      ApiClient().setHttpClientForTesting(MockClient((req) async {
        recordedCalls.add('${req.method} ${req.url.path}');

        if (req.method == 'GET' && req.url.path == '/api/documents') {
          return http.Response(jsonEncode({'ok': true, 'data': []}), 200);
        }
        if (req.method == 'POST' && req.url.path == '/api/documents') {
          return http.Response(
            jsonEncode({
              'ok': true,
              'data': {'id': 'doc_pg_100'}
            }),
            201,
          );
        }
        if (req.method == 'PATCH' && req.url.path == '/api/documents/doc_pg_100/status') {
          return http.Response(jsonEncode({'ok': true, 'data': {}}), 200);
        }
        if (req.method == 'GET' && req.url.path == '/api/results') {
          return http.Response(jsonEncode({'ok': true, 'data': []}), 200);
        }
        if (req.method == 'POST' && req.url.path == '/api/results') {
          return http.Response(
            jsonEncode({
              'ok': true,
              'data': {
                'id': 'eval_pg_900',
                'studentId': 'usr_001',
                'studentName': 'Ricardo Arias',
                'studentGrade': '11° Grado',
                'teacherId': 'doc_001',
                'teacherName': 'Prof. Alejandro Méndez',
                'moduleId': 'mod_contemporanea',
                'moduleTitle': 'Panamá contemporánea',
                'sectionTitle': '9 de enero de 1964',
                'activityTitle': 'Prueba API',
                'score': 94.0,
                'observations': 'Sincronizado',
                'createdAt': '2026-12-06T20:00:00Z',
              }
            }),
            201,
          );
        }
        if (req.method == 'GET' && req.url.path == '/api/students') {
          return http.Response(
            jsonEncode({
              'ok': true,
              'data': [
                {
                  'id': 'usr_001',
                  'name': 'Ricardo Arias',
                  'email': 'r.arias@academia.edu.pa',
                  'grade': '11° Grado',
                  'section': 'Sección A',
                  'progress': 0.85,
                  'studyHours': '45.0h',
                  'lastActive': '2026-12-06T20:00:00Z',
                  'status': 'Activo',
                  'activeModule': 'Panamá contemporánea',
                  'documentsRead': 4,
                }
              ],
            }),
            200,
          );
        }
        if (req.method == 'PUT' && req.url.path == '/api/progress/reading') {
          return http.Response(jsonEncode({'ok': true, 'data': {}}), 200);
        }
        return http.Response(jsonEncode({'ok': true, 'data': {}}), 200);
      }));

      final doc = await DocumentStorageService().addDocument(
        title: 'Acta de Soberanía 1977',
        description: 'Material de prueba',
        author: 'Archivo Nacional',
        moduleId: 'mod_contemporanea',
        moduleTitle: 'Panamá contemporánea',
        sectionTitle: '9 de enero de 1964',
        sourceFilePath: 'assets/modules/contemporanea/documents/PDF_9 ENERO 1964_WTRIBALDOS_2023.pdf',
        fileName: 'acta_1977.pdf',
        fileSizeBytes: 50000,
        teacherId: 'doc_001',
        teacherName: 'Prof. Alejandro Méndez',
        status: DocumentPublicationStatus.draft,
      );
      expect(doc.id, 'doc_pg_100');

      await DocumentStorageService().setPublicationStatus(
        doc.id,
        DocumentPublicationStatus.published,
      );

      final evalRes = await EvaluationStorageService().saveEvaluation(
        studentId: 'usr_001',
        teacherId: 'doc_001',
        teacherName: 'Prof. Alejandro Méndez',
        moduleId: 'mod_contemporanea',
        moduleTitle: 'Panamá contemporánea',
        sectionTitle: '9 de enero de 1964',
        activityTitle: 'Prueba API',
        score: 94.0,
        observations: 'Sincronizado',
      );
      expect(evalRes.id, 'eval_pg_900');

      final students = await StudentTrackingService().fetchStudentsFromBackend();
      expect(students.firstWhere((s) => s.id == 'usr_001').progress, 0.85);

      await ProgressService().setPdfLastPage('seed_doc_01', 7);

      expect(recordedCalls, containsAll([
        'GET /api/documents',
        'POST /api/documents',
        'PATCH /api/documents/doc_pg_100/status',
        'GET /api/results',
        'POST /api/results',
        'GET /api/students',
        'PUT /api/progress/reading',
      ]));
    });
  });
}
