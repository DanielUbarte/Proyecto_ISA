import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Configuración centralizada de conexión HTTP/HTTPS al backend REST de Panamá Histórica.
/// Soporta `--dart-define=API_BASE_URL=http://<IP_LOCAL>:8080` y ajuste en tiempo de ejecución
/// para pruebas desde dispositivo Android físico en red LAN sin exponer PostgreSQL.
class ApiConfig {
  static const String _prefsBaseUrlKey = 'ph_api_base_url_v1';

  /// URL inyectada en tiempo de compilación (--dart-define=API_BASE_URL=...).
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// IP local recomendada de la estación Windows en red Wi-Fi LAN para pruebas Android.
  static const String suggestedLanUrl = 'http://192.168.1.9:8080';

  static String? _runtimeOverride;
  static bool _loadedFromPrefs = false;

  static bool get isTestEnvironment =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// Retorna la URL base activa o cadena vacía si el modo backend está deshabilitado.
  static String get baseUrl {
    if (_runtimeOverride != null) {
      return _normalize(_runtimeOverride!);
    }
    if (_envBaseUrl.trim().isNotEmpty) {
      return _normalize(_envBaseUrl);
    }
    if (isTestEnvironment) {
      return '';
    }
    if (!kIsWeb && Platform.isAndroid) {
      return suggestedLanUrl;
    }
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      return 'http://127.0.0.1:8080';
    }
    return '';
  }

  static bool get isConfigured => baseUrl.isNotEmpty;

  static Future<void> loadSavedBaseUrl() async {
    if (_loadedFromPrefs || isTestEnvironment) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsBaseUrlKey);
      if (saved != null && saved.trim().isNotEmpty && _envBaseUrl.trim().isEmpty) {
        _runtimeOverride = _normalize(saved);
      }
    } catch (_) {}
    _loadedFromPrefs = true;
  }

  static Future<void> saveBaseUrl(String url) async {
    final normalized = _normalize(url);
    _runtimeOverride = normalized.isEmpty ? null : normalized;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (normalized.isEmpty) {
        await prefs.remove(_prefsBaseUrlKey);
      } else {
        await prefs.setString(_prefsBaseUrlKey, normalized);
      }
    } catch (_) {}
  }

  @visibleForTesting
  static void setOverrideForTesting(String? url) {
    _runtimeOverride = url == null ? null : _normalize(url);
  }

  static String _normalize(String raw) {
    var clean = raw.trim();
    while (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }
}
