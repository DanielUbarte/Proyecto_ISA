import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

/// Hasher criptográfico basado en PBKDF2-HMAC-SHA256 con salt aleatorio individual.
/// Formato almacenado: `pbkdf2_sha256$<iteraciones>$<salt_b64>$<hash_b64>`
class PasswordHasher {
  static const String _algorithmPrefix = 'pbkdf2_sha256';
  static const int _defaultIterations = 100000;
  static const int _saltBytes = 16;
  static const int _keyLengthBytes = 32;

  /// Genera un hash seguro con salt único por contraseña usando CSPRNG.
  static String hashPassword(String plainPassword, {int iterations = _defaultIterations}) {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(_saltBytes, (_) => random.nextInt(256)),
    );
    final derived = _pbkdf2HmacSha256(
      password: utf8.encode(plainPassword),
      salt: salt,
      iterations: iterations,
      keyLength: _keyLengthBytes,
    );
    return '$_algorithmPrefix\$$iterations\$${base64UrlEncode(salt)}\$${base64UrlEncode(derived)}';
  }

  /// Verifica una contraseña en texto plano contra el hash almacenado usando
  /// comparación en tiempo constante para evitar ataques de temporización.
  static bool verifyPassword(String plainPassword, String storedHash) {
    final parts = storedHash.split('\$');
    if (parts.length != 4 || parts[0] != _algorithmPrefix) {
      return false;
    }

    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations < 1000) {
      return false;
    }

    try {
      final salt = base64Url.decode(parts[2]);
      final expected = base64Url.decode(parts[3]);
      final actual = _pbkdf2HmacSha256(
        password: utf8.encode(plainPassword),
        salt: salt,
        iterations: iterations,
        keyLength: expected.length,
      );
      return constantTimeEquals(actual, expected);
    } catch (_) {
      return false;
    }
  }

  static bool constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static Uint8List _pbkdf2HmacSha256({
    required List<int> password,
    required List<int> salt,
    required int iterations,
    required int keyLength,
  }) {
    const hashLen = 32; // SHA-256
    final blockCount = (keyLength + hashLen - 1) ~/ hashLen;
    final output = Uint8List(blockCount * hashLen);
    final hmac = Hmac(sha256, password);

    for (var block = 1; block <= blockCount; block++) {
      final blockInput = Uint8List(salt.length + 4)
        ..setRange(0, salt.length, salt)
        ..[salt.length] = (block >> 24) & 0xff
        ..[salt.length + 1] = (block >> 16) & 0xff
        ..[salt.length + 2] = (block >> 8) & 0xff
        ..[salt.length + 3] = block & 0xff;

      var u = Uint8List.fromList(hmac.convert(blockInput).bytes);
      final t = Uint8List.fromList(u);

      for (var i = 1; i < iterations; i++) {
        u = Uint8List.fromList(hmac.convert(u).bytes);
        for (var j = 0; j < hashLen; j++) {
          t[j] ^= u[j];
        }
      }

      output.setRange((block - 1) * hashLen, block * hashLen, t);
    }

    return Uint8List.sublistView(output, 0, keyLength);
  }
}
