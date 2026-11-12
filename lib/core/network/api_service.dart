import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 20);

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');

    try {
      final response = await _client
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(_timeout);

      return _parseResponse(response);
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server timeout. Periksa alamat IP dan koneksi jaringan.',
      );
    } on SocketException catch (error) {
      throw Exception(
        'Server tidak dapat dijangkau. Periksa IP, Wi-Fi, dan firewall. Detail: ${error.message}',
      );
    } on http.ClientException catch (error) {
      throw Exception('Koneksi HTTP gagal: ${error.message}');
    }
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    String? token,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');

    try {
      final response = await _client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      return _parseResponse(response);
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server timeout. Periksa alamat IP dan koneksi jaringan.',
      );
    } on SocketException catch (error) {
      throw Exception(
        'Server tidak dapat dijangkau. Periksa IP, Wi-Fi, dan firewall. Detail: ${error.message}',
      );
    } on http.ClientException catch (error) {
      throw Exception('Koneksi HTTP gagal: ${error.message}');
    }
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    dynamic json;

    try {
      json = jsonDecode(response.body);
    } on FormatException {
      throw Exception(
        'Respons server tidak valid (${response.statusCode}).',
      );
    }

    if (json is! Map<String, dynamic>) {
      throw Exception(
        'Format respons server tidak sesuai (${response.statusCode}).',
      );
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        json['success'] == true) {
      return json;
    }

    throw Exception(
      json['message']?.toString() ??
          'Permintaan gagal (${response.statusCode}).',
    );
  }
}
