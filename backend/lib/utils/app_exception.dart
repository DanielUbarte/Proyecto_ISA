/// Excepción base estructurada para errores controlados del backend.
class AppException implements Exception {
  final int statusCode;
  final String code;
  final String message;

  const AppException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  @override
  String toString() => 'AppException($statusCode, $code): $message';
}

class ValidationException extends AppException {
  const ValidationException(String message, {super.code = 'VALIDATION_ERROR'})
      : super(statusCode: 400, message: message);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException(
      [String message = 'No autenticado o sesión inválida.'])
      : super(statusCode: 401, code: 'UNAUTHORIZED', message: message);
}

class ForbiddenException extends AppException {
  const ForbiddenException(
      [String message = 'No cuenta con permisos para realizar esta operación.'])
      : super(statusCode: 403, code: 'FORBIDDEN', message: message);
}

class NotFoundException extends AppException {
  const NotFoundException([String message = 'Recurso no encontrado.'])
      : super(statusCode: 404, code: 'NOT_FOUND', message: message);
}

class ConflictException extends AppException {
  const ConflictException(String message, {super.code = 'CONFLICT'})
      : super(statusCode: 409, message: message);
}

class ServiceUnavailableException extends AppException {
  const ServiceUnavailableException(
      [String message = 'Servicio de base de datos no disponible.'])
      : super(statusCode: 503, code: 'SERVICE_UNAVAILABLE', message: message);
}
