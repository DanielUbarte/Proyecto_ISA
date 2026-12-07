import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'app_exception.dart';
import 'password_hasher.dart';

/// Payload decodificado de un token firmado JWT HS256.
class JwtClaims {
  final String userId;
  final String roleCode;
  final String sessionId;
  final DateTime issuedAt;
  final DateTime expiresAt;

  const JwtClaims({
    required this.userId,
    required this.roleCode,
    required this.sessionId,
    required this.issuedAt,
    required this.expiresAt,
  });
}

/// Servicio para emitir y validar tokens firmados con HMAC-SHA256 (HS256)
/// y generar huellas SHA-256 para almacenamiento seguro en `user_sessions`.
class JwtService {
  final List<int> _secretBytes;
  final Duration tokenTtl;

  JwtService({
    required String secret,
    this.tokenTtl = const Duration(hours: 24),
  }) : _secretBytes = utf8.encode(secret) {
    if (_secretBytes.length < 32) {
      throw ArgumentError('JWT_SECRET debe tener al menos 32 bytes.');
    }
  }

  /// Genera un JWT HS256 con expiración definida.
  String issueToken({
    required String userId,
    required String roleCode,
    required String sessionId,
    DateTime? now,
  }) {
    final current = (now ?? DateTime.now()).toUtc();
    final expires = current.add(tokenTtl);

    final header = _base64UrlNoPad(utf8.encode(jsonEncode({
      'alg': 'HS256',
      'typ': 'JWT',
    })));

    final payload = _base64UrlNoPad(utf8.encode(jsonEncode({
      'sub': userId,
      'role': roleCode,
      'sid': sessionId,
      'iat': current.millisecondsSinceEpoch ~/ 1000,
      'exp': expires.millisecondsSinceEpoch ~/ 1000,
    })));

    final signingInput = '$header.$payload';
    final sig = Hmac(sha256, _secretBytes).convert(utf8.encode(signingInput)).bytes;
    return '$signingInput.${_base64UrlNoPad(sig)}';
  }

  /// Valida firma HMAC-SHA256, estructura y fecha de expiración del token.
  JwtClaims verifyToken(String token, {DateTime? now}) {
    final parts = token.split('.');
    if (parts.length != 3) {
      throw const UnauthorizedException('Token de autenticación con formato inválido.');
    }

    final signingInput = '${parts[0]}.${parts[1]}';
    final expectedSig =
        Hmac(sha256, _secretBytes).convert(utf8.encode(signingInput)).bytes;
    final actualSig = _decodeBase64Url(parts[2]);

    if (!PasswordHasher.constantTimeEquals(actualSig, expectedSig)) {
      throw const UnauthorizedException('Firma de token inválida.');
    }

    try {
      final headerJson = jsonDecode(utf8.decode(_decodeBase64Url(parts[0])));
      if (headerJson is! Map || headerJson['alg'] != 'HS256') {
        throw const UnauthorizedException('Algoritmo de token no admitido.');
      }

      final payload = jsonDecode(utf8.decode(_decodeBase64Url(parts[1])));
      if (payload is! Map<String, dynamic>) {
        throw const UnauthorizedException('Carga útil de token inválida.');
      }

      final sub = payload['sub'] as String?;
      final role = payload['role'] as String?;
      final sid = payload['sid'] as String?;
      final iat = (payload['iat'] as num?)?.toInt();
      final exp = (payload['exp'] as num?)?.toInt();

      if (sub == null || role == null || sid == null || iat == null || exp == null) {
        throw const UnauthorizedException('Token incompleto.');
      }

      final issuedAt = DateTime.fromMillisecondsSinceEpoch(iat * 1000, isUtc: true);
      final expiresAt = DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true);
      final current = (now ?? DateTime.now()).toUtc();

      if (!current.isBefore(expiresAt)) {
        throw const UnauthorizedException('La sesión ha expirado.');
      }

      return JwtClaims(
        userId: sub,
        roleCode: role,
        sessionId: sid,
        issuedAt: issuedAt,
        expiresAt: expiresAt,
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnauthorizedException('No se pudo validar el token de sesión.');
    }
  }

  /// Hash SHA-256 hexadecimal del token para persistirlo de forma segura en `user_sessions`.
  static String hashToken(String rawToken) {
    return sha256.convert(utf8.encode(rawToken)).toString();
  }

  static String _base64UrlNoPad(List<int> bytes) {
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  static List<int> _decodeBase64Url(String input) {
    final normalized = base64Url.normalize(input);
    return base64Url.decode(normalized);
  }
}
