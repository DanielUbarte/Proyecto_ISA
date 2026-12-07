import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

/// Error devuelto explícitamente por el backend REST (4xx / 5xx).
class ApiServerException implements Exception {
  final int statusCode;
  final String code;
  final String message;

  const ApiServerException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  bool get isAuthOrPermissionError => statusCode == 401 || statusCode == 403;

  @override
  String toString() => message;
}

/// Error de red o tiempo límite que indica que el servidor no está alcanzable
/// (permite activar el respaldo offline sin perder datos locales).
class ApiNetworkException implements Exception {
  final String message;
  const ApiNetworkException(this.message);

  @override
  String toString() => message;
}

/// Cliente HTTP centralizado para comunicación segura entre Flutter y el backend Dart.
/// Nunca conecta directamente a PostgreSQL; administra el token Bearer y cabeceras.
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  static const String _tokenPrefsKey = 'ph_auth_bearer_token_v1';
  static const Duration _defaultTimeout = Duration(seconds: 4);

  http.Client _httpClient = http.Client();
  String? _authToken;
  bool _tokenLoaded = false;

  String? get authToken => _authToken;
  bool get hasToken => _authToken != null && _authToken!.isNotEmpty;
  bool get isBackendAvailable => ApiConfig.isConfigured;

  @visibleForTesting
  void setHttpClientForTesting(http.Client client) {
    _httpClient = client;
  }

  @visibleForTesting
  void resetForTesting() {
    _httpClient = http.Client();
    _authToken = null;
    _tokenLoaded = false;
  }

  Future<void> loadToken() async {
    await ApiConfig.loadSavedBaseUrl();
    if (_tokenLoaded && _authToken != null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _authToken = prefs.getString(_tokenPrefsKey);
    } catch (_) {}
    _tokenLoaded = true;
  }

  Future<void> saveToken(String? token) async {
    _authToken = token;
    _tokenLoaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token == null || token.isEmpty) {
        await prefs.remove(_tokenPrefsKey);
      } else {
        await prefs.setString(_tokenPrefsKey, token);
      }
    } catch (_) {}
  }

  Future<bool> checkHealth() async {
    if (!ApiConfig.isConfigured) return false;
    try {
      final data = await get('/api/health', requireAuthToken: false);
      return data is Map<String, dynamic> && data['databaseConnected'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParams,
    bool requireAuthToken = true,
  }) =>
      _send(
        method: 'GET',
        path: path,
        queryParams: queryParams,
        requireAuthToken: requireAuthToken,
      );

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool requireAuthToken = true,
  }) =>
      _send(
        method: 'POST',
        path: path,
        body: body,
        requireAuthToken: requireAuthToken,
      );

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool requireAuthToken = true,
  }) =>
      _send(
        method: 'PUT',
        path: path,
        body: body,
        requireAuthToken: requireAuthToken,
      );

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    bool requireAuthToken = true,
  }) =>
      _send(
        method: 'PATCH',
        path: path,
        body: body,
        requireAuthToken: requireAuthToken,
      );

  Future<dynamic> delete(
    String path, {
    bool requireAuthToken = true,
  }) =>
      _send(
        method: 'DELETE',
        path: path,
        requireAuthToken: requireAuthToken,
      );

  Future<dynamic> _send({
    required String method,
    required String path,
    Map<String, String>? queryParams,
    Map<String, dynamic>? body,
    required bool requireAuthToken,
  }) async {
    if (!ApiConfig.isConfigured) {
      throw const ApiNetworkException('Backend HTTP no configurado.');
    }

    await loadToken();

    if (requireAuthToken && !hasToken) {
      throw const ApiNetworkException('No hay token de sesión remota activo.');
    }

    final baseUri = Uri.parse('${ApiConfig.baseUrl}$path');
    final uri = queryParams != null && queryParams.isNotEmpty
        ? baseUri.replace(queryParameters: queryParams)
        : baseUri;

    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      if (hasToken) 'Authorization': 'Bearer $_authToken',
    };

    try {
      final http.Response response;
      final encodedBody = body != null ? jsonEncode(body) : null;

      switch (method) {
        case 'GET':
          response = await _httpClient.get(uri, headers: headers).timeout(_defaultTimeout);
          break;
        case 'POST':
          response = await _httpClient
              .post(uri, headers: headers, body: encodedBody)
              .timeout(_defaultTimeout);
          break;
        case 'PUT':
          response = await _httpClient
              .put(uri, headers: headers, body: encodedBody)
              .timeout(_defaultTimeout);
          break;
        case 'PATCH':
          response = await _httpClient
              .patch(uri, headers: headers, body: encodedBody)
              .timeout(_defaultTimeout);
          break;
        case 'DELETE':
          response = await _httpClient
              .delete(uri, headers: headers)
              .timeout(_defaultTimeout);
          break;
        default:
          throw UnsupportedError('Método HTTP no soportado: $method');
      }

      final decoded = _decodeBody(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded is Map<String, dynamic> && decoded.containsKey('data')
            ? decoded['data']
            : decoded;
      }

      if (response.statusCode == 401) {
        // Invalidar token local si el servidor rechazó o revocó la sesión
        await saveToken(null);
      }

      final errMap = decoded is Map<String, dynamic> ? decoded['error'] : null;
      final errCode = errMap is Map<String, dynamic>
          ? (errMap['code'] as String? ?? 'HTTP_${response.statusCode}')
          : 'HTTP_${response.statusCode}';
      final errMsg = errMap is Map<String, dynamic>
          ? (errMap['message'] as String? ?? 'Error del servidor (${response.statusCode})')
          : 'Error del servidor (${response.statusCode})';

      throw ApiServerException(
        statusCode: response.statusCode,
        code: errCode,
        message: errMsg,
      );
    } on ApiServerException {
      rethrow;
    } on TimeoutException {
      throw const ApiNetworkException(
          'Tiempo de espera agotado al conectar con el servidor.');
    } on SocketException catch (e) {
      throw ApiNetworkException('Servidor inaccesible: ${e.message}');
    } on http.ClientException catch (e) {
      throw ApiNetworkException('Error de comunicación HTTP: ${e.message}');
    }
  }

  dynamic _decodeBody(String body) {
    if (body.trim().isEmpty) return {};
    try {
      return jsonDecode(body);
    } catch (_) {
      return {'raw': body};
    }
  }
}
