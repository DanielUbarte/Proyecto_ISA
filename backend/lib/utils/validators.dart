import 'dart:convert';
import 'app_exception.dart';

/// Utilidades de validación estricta de datos entrantes en endpoints REST.
class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static const Set<String> allowedDocExtensions = {
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'jfif',
    'webp',
  };

  static const Set<String> allowedDocStatuses = {
    'draft',
    'published',
    'archived',
  };

  static const Set<String> allowedTextSizes = {
    'Normal',
    'A+',
    'Grande',
  };

  static const Set<String> allowedActivityTypes = {
    'reading',
    'quiz',
    'historian_query',
    'tts_narration',
    'module_study',
  };

  static const int maxDocumentBytes = 25 * 1024 * 1024;

  static Map<String, dynamic> parseJsonObject(String rawBody) {
    if (rawBody.trim().isEmpty) {
      throw const ValidationException('El cuerpo de la solicitud JSON está vacío.');
    }
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is! Map<String, dynamic>) {
        throw const ValidationException(
            'El cuerpo de la solicitud debe ser un objeto JSON.');
      }
      return decoded;
    } on FormatException {
      throw const ValidationException('JSON con formato inválido.');
    }
  }

  static String requireNonEmptyString(
    Map<String, dynamic> body,
    String field, {
    String? label,
    int maxLength = 500,
  }) {
    final value = body[field];
    if (value is! String || value.trim().isEmpty) {
      throw ValidationException(
          'El campo "${label ?? field}" es obligatorio y debe ser texto.');
    }
    final clean = value.trim();
    if (clean.length > maxLength) {
      throw ValidationException(
          'El campo "${label ?? field}" excede la longitud máxima ($maxLength).');
    }
    return clean;
  }

  static String optionalString(
    Map<String, dynamic> body,
    String field, {
    String defaultValue = '',
    int maxLength = 2000,
  }) {
    final value = body[field];
    if (value == null) return defaultValue;
    if (value is! String) {
      throw ValidationException('El campo "$field" debe ser una cadena de texto.');
    }
    final clean = value.trim();
    if (clean.length > maxLength) {
      throw ValidationException(
          'El campo "$field" excede la longitud máxima ($maxLength).');
    }
    return clean;
  }

  static String requireValidEmail(Map<String, dynamic> body,
      {String field = 'email'}) {
    final email = requireNonEmptyString(body, field,
            label: 'correo electrónico', maxLength: 180)
        .toLowerCase();
    if (!_emailRegex.hasMatch(email)) {
      throw const ValidationException(
          'El formato del correo electrónico no es válido.');
    }
    return email;
  }

  static String requirePassword(Map<String, dynamic> body,
      {String field = 'password'}) {
    final raw = body[field];
    if (raw is! String || raw.trim().isEmpty) {
      throw const ValidationException('La contraseña es obligatoria.');
    }
    if (raw.length < 8 || raw.length > 128) {
      throw const ValidationException(
          'La contraseña debe tener entre 8 y 128 caracteres.');
    }
    return raw;
  }

  static double requireScore(Map<String, dynamic> body,
      {String field = 'score'}) {
    final raw = body[field];
    if (raw is! num) {
      throw const ValidationException(
          'La calificación debe ser un valor numérico.');
    }
    final score = raw.toDouble();
    if (score.isNaN || score < 0.0 || score > 100.0) {
      throw const ValidationException(
          'La calificación debe estar estrictamente entre 0 y 100.');
    }
    return double.parse(score.toStringAsFixed(2));
  }

  static int requirePositiveInt(
    Map<String, dynamic> body,
    String field, {
    int min = 1,
    int max = 1000000000,
  }) {
    final raw = body[field];
    if (raw is! int) {
      throw ValidationException('El campo "$field" debe ser un entero válido.');
    }
    if (raw < min || raw > max) {
      throw ValidationException(
          'El campo "$field" debe estar entre $min y $max.');
    }
    return raw;
  }

  static bool optionalBool(
      Map<String, dynamic> body, String field, bool defaultValue) {
    final raw = body[field];
    if (raw == null) return defaultValue;
    if (raw is! bool) {
      throw ValidationException('El campo "$field" debe ser booleano.');
    }
    return raw;
  }

  static String extractExtension(String fileName) {
    final clean = fileName.split('?').first.toLowerCase().trim();
    final parts = clean.split('.');
    return parts.length > 1 ? parts.last : '';
  }

  static String slugSectionId(String sectionTitle) {
    final normalized = sectionTitle
        .toLowerCase()
        .trim()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'sec_${normalized.isEmpty ? 'general' : normalized}';
  }
}
