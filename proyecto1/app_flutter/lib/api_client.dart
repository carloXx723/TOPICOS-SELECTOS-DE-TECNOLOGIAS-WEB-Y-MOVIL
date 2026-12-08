import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'models.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  String get _baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl.replaceFirst(RegExp(r'/$'), '');
    }
    return kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://10.0.2.2:8000/api';
  }

  Future<List<Producto>> catalogo() async {
    final json = await _get('/catalogo/');
    return (json['productos'] as List<dynamic>)
        .map((item) => Producto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Pedido> crearRecomendacion({
    required int productoId,
    required String intensidad,
    required String temperatura,
    required bool conLeche,
  }) async {
    final json = await _post('/recomendaciones/', {
      'producto_id': productoId,
      'intensidad': intensidad,
      'temperatura': temperatura,
      'con_leche': conLeche,
    });
    return Pedido.fromJson(json);
  }

  Future<Pedido> pedido(String folio) async {
    final json = await _get('/pedidos/${Uri.encodeComponent(folio)}/');
    return Pedido.fromJson(json);
  }

  Future<List<Pedido>> pedidos() async {
    final json = await _get('/pedidos/');
    return (json['pedidos'] as List<dynamic>)
        .map((item) => Pedido.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl$path'))
          .timeout(const Duration(seconds: 12));
      return _decode(response);
    } on TimeoutException {
      throw const ApiException('El servidor tardó demasiado en responder.');
    } on http.ClientException catch (error) {
      throw ApiException('No se pudo conectar con el servidor: $error');
    }
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl$path'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      return _decode(response);
    } on TimeoutException {
      throw const ApiException('El servidor tardó demasiado en responder.');
    } on http.ClientException catch (error) {
      throw ApiException('No se pudo conectar con el servidor: $error');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const ApiException('El servidor devolvió una respuesta inválida.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        body['error'] as String? ??
            'Error del servidor (${response.statusCode}).',
      );
    }
    return body;
  }
}
