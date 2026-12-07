import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../controllers/auth_controller.dart';
import '../controllers/document_controller.dart';
import '../controllers/evaluation_controller.dart';
import '../controllers/progress_controller.dart';
import '../controllers/user_controller.dart';
import '../database/query_executor.dart';
import '../middleware/auth_middleware.dart';
import '../services/auth_service.dart';
import '../utils/http_responses.dart';

/// Enrutador REST centralizado con protección por sesión Bearer y roles (RBAC).
class ApiRouter {
  final DbExecutor db;
  final AuthService authService;
  final AuthController authController;
  final UserController userController;
  final DocumentController documentController;
  final EvaluationController evaluationController;
  final ProgressController progressController;

  ApiRouter({
    required this.db,
    required this.authService,
    required this.authController,
    required this.userController,
    required this.documentController,
    required this.evaluationController,
    required this.progressController,
  });

  Future<Response> Function(Request, String) _withId(
    Pipeline pipeline,
    Future<Response> Function(Request req, String id) fn,
  ) {
    return (Request request, String id) async =>
        pipeline.addHandler((Request authed) => fn(authed, id))(request);
  }

  Handler buildHandler() {
    final router = Router();
    final auth = requireAuth(authService);
    final authenticated = const Pipeline().addMiddleware(auth);
    final teacherOnly =
        const Pipeline().addMiddleware(auth).addMiddleware(requireRole('teacher'));

    // ---- Verificación de salud y conectividad PostgreSQL ----
    Future<Response> healthHandler(Request _) async {
      final dbOk = await db.checkHealth();
      return HttpResponses.ok(
        {
          'service': 'panama-historica-api',
          'databaseConnected': dbOk,
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        },
        statusCode: dbOk ? 200 : 503,
      );
    }

    router.get('/health', healthHandler);
    router.get('/api/health', healthHandler);

    // ---- Autenticación pública ----
    router.post('/api/auth/login', authController.login);
    router.post('/api/auth/teacher/login', authController.loginTeacher);
    router.post('/api/auth/register', authController.register);

    // ---- Sesión y usuario autenticado ----
    router.post('/api/auth/logout', authenticated.addHandler(authController.logout));
    router.get('/api/auth/me', authenticated.addHandler(authController.me));
    router.get('/api/users/me', authenticated.addHandler(userController.getMyProfile));
    router.put('/api/users/me', authenticated.addHandler(userController.updateMyProfile));
    router.get('/api/settings', authenticated.addHandler(userController.getSettings));
    router.put('/api/settings', authenticated.addHandler(userController.updateSettings));

    // ---- Estudiantes y docentes (seguimiento RBAC) ----
    router.get('/api/students', teacherOnly.addHandler(userController.listStudents));
    router.get('/api/students/<id>',
        _withId(authenticated, userController.getStudentDetail));
    router.get('/api/teachers', teacherOnly.addHandler(userController.listTeachers));

    // ---- Módulos, secciones y documentos educativos ----
    router.get('/api/modules', authenticated.addHandler(documentController.listModules));
    router.get('/api/modules/<id>/sections',
        _withId(authenticated, documentController.listSections));
    router.get('/api/documents', authenticated.addHandler(documentController.listDocuments));
    router.get('/api/documents/<id>',
        _withId(authenticated, documentController.getDocument));
    router.post('/api/documents', teacherOnly.addHandler(documentController.createDocument));
    router.put('/api/documents/<id>',
        _withId(teacherOnly, documentController.updateDocument));
    router.patch('/api/documents/<id>/status',
        _withId(teacherOnly, documentController.updateStatus));
    router.delete('/api/documents/<id>',
        _withId(teacherOnly, documentController.deleteDocument));
    router.post('/api/documents/<id>/chunks',
        _withId(teacherOnly, documentController.indexChunks));
    router.get('/api/rag/search', authenticated.addHandler(documentController.searchRag));

    // ---- Evaluaciones académicas y resultados ----
    router.get('/api/evaluations',
        authenticated.addHandler(evaluationController.listEvaluations));
    router.get('/api/results/analytics',
        authenticated.addHandler(evaluationController.analytics));
    router.get('/api/results', authenticated.addHandler(evaluationController.listResults));
    router.post('/api/results', teacherOnly.addHandler(evaluationController.saveResult));
    router.put('/api/results/<id>',
        _withId(teacherOnly, evaluationController.updateResult));
    router.delete('/api/results/<id>',
        _withId(teacherOnly, evaluationController.deleteResult));

    // ---- Progreso de lectura, progreso modular y actividades ----
    router.get('/api/progress/reading',
        authenticated.addHandler(progressController.getReadingProgress));
    router.put('/api/progress/reading',
        authenticated.addHandler(progressController.upsertReadingProgress));
    router.get('/api/progress/modules',
        authenticated.addHandler(progressController.getModuleProgress));
    router.put('/api/progress/modules/<id>',
        _withId(authenticated, progressController.upsertModuleProgress));
    router.get('/api/activities', authenticated.addHandler(progressController.listActivities));
    router.post('/api/activities', authenticated.addHandler(progressController.recordActivity));

    router.all('/<ignored|.*>', (Request _) {
      return HttpResponses.error(
        statusCode: 404,
        code: 'ROUTE_NOT_FOUND',
        message: 'La ruta solicitada no existe en la API.',
      );
    });

    return router.call;
  }
}
