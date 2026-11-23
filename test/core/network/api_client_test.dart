import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/core/storage/token_storage.dart';

class _MemoryTokenStore implements TokenStore {
  _MemoryTokenStore([this.token]);

  String? token;
  bool deleted = false;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> delete() async {
    token = null;
    deleted = true;
  }
}

void main() {
  test('sends pagination query and bearer token', () async {
    final tokenStore = _MemoryTokenStore('jwt-for-test');
    final client = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/products');
        expect(request.url.queryParameters, {'page': '2', 'limit': '20'});
        expect(request.headers['Authorization'], 'Bearer jwt-for-test');
        return http.Response('{"success":true}', 200);
      }),
      tokenStorage: tokenStore,
    );

    expect(
      await client.get(
        '/products',
        queryParameters: {'page': 2, 'limit': 20, 'search': null},
      ),
      {'success': true},
    );
  });

  test('sends JSON and deletes the token after a 401 response', () async {
    final tokenStore = _MemoryTokenStore('expired-token');
    final client = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(jsonDecode(request.body), {'email': 'user@example.com'});
        return http.Response(
          '{"success":false,"message":"Token tidak valid."}',
          401,
        );
      }),
      tokenStorage: tokenStore,
    );

    await expectLater(
      client.post('/login', body: {'email': 'user@example.com'}),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'statusCode', 401)
            .having((error) => error.message, 'message', 'Token tidak valid.'),
      ),
    );
    expect(tokenStore.deleted, isTrue);
  });
}
