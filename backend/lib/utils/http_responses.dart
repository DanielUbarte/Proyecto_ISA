import 'dart:convert';
import 'package:shelf/shelf.dart';

/// Constructores estandarizados de respuestas HTTP JSON.
class HttpResponses {
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json; charset=utf-8',
  };

  static Response ok(Object data, {int statusCode = 200}) {
    return Response(
      statusCode,
      headers: _jsonHeaders,
      body: jsonEncode({
        'ok': true,
        'data': data,
      }),
    );
  }

  static Response created(Object data) => ok(data, statusCode: 201);

  static Response error({
    required int statusCode,
    required String code,
    required String message,
  }) {
    return Response(
      statusCode,
      headers: _jsonHeaders,
      body: jsonEncode({
        'ok': false,
        'error': {
          'code': code,
          'message': message,
        },
      }),
    );
  }
}
