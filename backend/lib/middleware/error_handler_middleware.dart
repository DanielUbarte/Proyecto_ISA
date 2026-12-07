import 'package:shelf/shelf.dart';
import '../utils/app_exception.dart';
import '../utils/http_responses.dart';

/// Middleware global para capturar excepciones de negocio y errores internos
/// sin exponer detalles sensibles de PostgreSQL ni trazas de pila al cliente.
Middleware errorHandlerMiddleware() {
  return (Handler innerHandler) {
    return (Request request) async {
      try {
        return await innerHandler(request);
      } on AppException catch (e) {
        return HttpResponses.error(
          statusCode: e.statusCode,
          code: e.code,
          message: e.message,
        );
      } catch (e) {
        // Error inesperado: respuesta genérica segura
        return HttpResponses.error(
          statusCode: 500,
          code: 'INTERNAL_SERVER_ERROR',
          message: 'Ocurrió un error interno inesperado al procesar la solicitud.',
        );
      }
    };
  };
}
