import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:keramik_dinoyo_mobile/config/api_config.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/core/storage/token_storage.dart';

class ApiClient {
  ApiClient({
    http.Client? client,
    TokenStore? tokenStorage,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage.instance,
        _baseUrl =
            baseUrl ?? (ApiConfig.isConfigured ? ApiConfig.baseUrl : null);

  static final ApiClient instance = ApiClient();

  final http.Client _client;
  final TokenStore _tokenStorage;
  final String? _baseUrl;
  static const _timeout = Duration(seconds: 20);

  Future<Object?> get(
    String path, {
    Map<String, Object?> queryParameters = const {},
  }) {
    return _send('GET', path, queryParameters: queryParameters);
  }

  Future<Object?> post(
    String path, {
    Object? body,
    Duration? timeout,
  }) {
    return _send('POST', path, body: body, timeout: timeout);
  }

  Future<Object?> put(String path, {Object? body}) {
    return _send('PUT', path, body: body);
  }

  Future<Object?> patch(String path, {Object? body}) {
    return _send('PATCH', path, body: body);
  }

  Future<Object?> delete(String path, {Object? body}) {
    return _send('DELETE', path, body: body);
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, Object?> queryParameters = const {},
    Object? body,
    Duration? timeout,
  }) async {
    if (_baseUrl == null) {
      throw ApiException(ApiConfig.configurationError);
    }

    final baseUrl = '$_baseUrl/';
    final normalizedPath = path.replaceFirst(RegExp(r'^/+'), '');
    final uri = Uri.parse(baseUrl).resolve(normalizedPath).replace(
      queryParameters: {
        for (final entry in queryParameters.entries)
          if (entry.value != null && '${entry.value}'.isNotEmpty)
            entry.key: '${entry.value}',
      },
    );

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
    };
    final token = await _tokenStorage.read();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);
    final requestTimeout = timeout ?? _timeout;

    try {
      final streamed = await _client.send(request).timeout(requestTimeout);
      final response =
          await http.Response.fromStream(streamed).timeout(requestTimeout);
      final decoded = _decodeResponse(response);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (response.statusCode == 401) await _tokenStorage.delete();
        throw ApiException(
          _responseMessage(decoded) ?? 'Permintaan ke server gagal.',
          statusCode: response.statusCode,
        );
      }

      return decoded;
    } on TimeoutException {
      throw const ApiException(
        'Koneksi ke server terlalu lama. Periksa jaringan lalu coba lagi.',
      );
    } on SocketException {
      throw const ApiException(
        'Backend tidak dapat dijangkau. Periksa koneksi internet dan alamat API.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Koneksi ke backend terputus. Coba lagi beberapa saat.',
      );
    }
  }

  Object? _decodeResponse(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        throw const ApiException('Backend mengirim respons yang tidak valid.');
      }
      return null;
    }
  }

  String? _responseMessage(Object? response) {
    if (response is Map<String, dynamic> &&
        response['message'] is String &&
        (response['message'] as String).isNotEmpty) {
      return response['message'] as String;
    }
    return null;
  }
}
