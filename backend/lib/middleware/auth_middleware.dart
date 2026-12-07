import 'package:shelf/shelf.dart';
import '../models/auth_context.dart';
import '../services/auth_service.dart';
import '../utils/app_exception.dart';

const String authContextKey = 'panama.authContext';

/// Extrae el contexto autenticado inyectado por [requireAuth].
AuthContext getAuthContext(Request request) {
  final ctx = request.context[authContextKey];
  if (ctx is! AuthContext) {
    throw const UnauthorizedException('Se requiere autenticación válida.');
  }
  return ctx;
}

/// Protege una ruta exigiendo token Bearer JWT firmado y sesión activa en PostgreSQL.
Middleware requireAuth(AuthService authService) {
  return (Handler innerHandler) {
    return (Request request) async {
      final header = request.headers['authorization'] ??
          request.headers['Authorization'];
      if (header == null || !header.startsWith('Bearer ')) {
        throw const UnauthorizedException(
            'Encabezado Authorization Bearer requerido.');
      }

      final token = header.substring(7).trim();
      if (token.isEmpty) {
        throw const UnauthorizedException('Token Bearer vacío.');
      }

      final ctx = await authService.authenticateBearerToken(token);
      final updatedRequest = request.change(
        context: {authContextKey: ctx},
      );
      return innerHandler(updatedRequest);
    };
  };
}

/// Restringe el acceso únicamente al rol especificado ('teacher' o 'student').
Middleware requireRole(String requiredRole) {
  return (Handler innerHandler) {
    return (Request request) async {
      final ctx = getAuthContext(request);
      if (ctx.roleCode != requiredRole) {
        throw ForbiddenException(
          'Acceso restringido al rol "$requiredRole".',
        );
      }
      return innerHandler(request);
    };
  };
}
