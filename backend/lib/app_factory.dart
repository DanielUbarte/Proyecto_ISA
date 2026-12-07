import 'package:shelf/shelf.dart';
import 'package:panama_historica_backend/config/env_config.dart';
import 'package:panama_historica_backend/controllers/auth_controller.dart';
import 'package:panama_historica_backend/controllers/document_controller.dart';
import 'package:panama_historica_backend/controllers/evaluation_controller.dart';
import 'package:panama_historica_backend/controllers/progress_controller.dart';
import 'package:panama_historica_backend/controllers/user_controller.dart';
import 'package:panama_historica_backend/database/query_executor.dart';
import 'package:panama_historica_backend/middleware/cors_middleware.dart';
import 'package:panama_historica_backend/middleware/error_handler_middleware.dart';
import 'package:panama_historica_backend/repositories/document_repository.dart';
import 'package:panama_historica_backend/repositories/evaluation_repository.dart';
import 'package:panama_historica_backend/repositories/progress_repository.dart';
import 'package:panama_historica_backend/repositories/user_repository.dart';
import 'package:panama_historica_backend/routes/api_router.dart';
import 'package:panama_historica_backend/services/auth_service.dart';
import 'package:panama_historica_backend/services/document_service.dart';
import 'package:panama_historica_backend/services/evaluation_service.dart';
import 'package:panama_historica_backend/services/progress_service.dart';
import 'package:panama_historica_backend/services/user_service.dart';
import 'package:panama_historica_backend/utils/jwt_service.dart';

/// Ensambla todas las dependencias del servidor HTTP sobre un [DbExecutor]
/// (PostgreSQL real en ejecución o ejecutor simulado en pruebas).
Handler createBackendApplication({
  required DbExecutor db,
  required EnvConfig config,
  bool includeRequestLogs = true,
}) {
  final userRepo = UserRepository(db);
  final docRepo = DocumentRepository(db);
  final evalRepo = EvaluationRepository(db);
  final progressRepo = ProgressRepository(db);

  final jwtService = JwtService(
    secret: config.jwtSecret,
    tokenTtl: Duration(hours: config.tokenTtlHours),
  );

  final authService = AuthService(userRepo, jwtService);
  final userService = UserService(userRepo, progressRepo);
  final docService = DocumentService(docRepo);
  final evalService = EvaluationService(evalRepo, docRepo);
  final progressService = ProgressService(progressRepo);

  final apiRouter = ApiRouter(
    db: db,
    authService: authService,
    authController: AuthController(authService, userService),
    userController: UserController(userService),
    documentController: DocumentController(docService),
    evaluationController: EvaluationController(evalService),
    progressController: ProgressController(progressService),
  );

  var pipeline = const Pipeline()
      .addMiddleware(corsMiddleware())
      .addMiddleware(errorHandlerMiddleware());

  if (includeRequestLogs) {
    pipeline = pipeline.addMiddleware(logRequests());
  }

  return pipeline.addHandler(apiRouter.buildHandler());
}
