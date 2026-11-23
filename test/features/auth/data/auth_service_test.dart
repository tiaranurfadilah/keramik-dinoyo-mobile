import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/core/storage/token_storage.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/services/auth_service.dart';

class _MemoryTokenStore implements TokenStore {
  String? token = 'test-jwt';

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> delete() async => token = null;
}

void main() {
  test('registers with backend-supported fields and persists returned session', () async {
    final tokenStore = _MemoryTokenStore()..token = null;
    final client = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      tokenStorage: tokenStore,
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/register');
        expect(jsonDecode(request.body), {
          'name': 'New User',
          'email': 'new@example.com',
          'password': 'password123',
        });
        return http.Response(
          '{"success":true,"data":{"token":"registered-jwt","user":{"id":9,"name":"New User","email":"new@example.com","role":{"name":"customer"}}}}',
          201,
        );
      }),
    );
    final service = AuthService(apiClient: client, tokenStorage: tokenStore);

    await service.register(
      name: ' New User ',
      email: ' new@example.com ',
      password: 'password123',
      phone: '08123456789',
    );

    expect(tokenStore.token, 'registered-jwt');
    expect(service.currentUser?['role'], {'name': 'customer'});
  });

  test('saves login token and user from the backend response', () async {
    final tokenStore = _MemoryTokenStore()..token = null;
    final client = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      tokenStorage: tokenStore,
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/login');
        expect(
          jsonDecode(request.body),
          {'email': 'user@example.com', 'password': 'password123'},
        );
        return http.Response(
          '{"success":true,"data":{"token":"new-jwt","user":{"id":7,"name":"User","email":"user@example.com"}}}',
          200,
        );
      }),
    );
    final service = AuthService(
      apiClient: client,
      tokenStorage: tokenStore,
    );

    await service.login('user@example.com', 'password123');

    expect(tokenStore.token, 'new-jwt');
    expect(service.currentUser?['id'], 7);
    expect(service.currentName, 'User');
  });

  test('restores session from the authenticated me response', () async {
    final tokenStore = _MemoryTokenStore();
    final client = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      tokenStorage: tokenStore,
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/me');
        expect(request.headers['Authorization'], 'Bearer test-jwt');
        return http.Response(
          '{"success":true,"data":{"user":{"id":7,"name":"User","email":"user@example.com"}}}',
          200,
        );
      }),
    );
    final service = AuthService(
      apiClient: client,
      tokenStorage: tokenStore,
    );

    expect(await service.restoreSession(), isTrue);
    expect(service.currentUser?['id'], 7);
  });

  test('clears an invalid stored token when me returns 401', () async {
    final tokenStore = _MemoryTokenStore();
    final client = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      tokenStorage: tokenStore,
      client: MockClient(
        (_) async => http.Response(
          '{"success":false,"message":"Token tidak valid."}',
          401,
        ),
      ),
    );
    final service = AuthService(
      apiClient: client,
      tokenStorage: tokenStore,
    );

    expect(await service.restoreSession(), isFalse);
    expect(tokenStore.token, isNull);
    expect(service.currentUser, isNull);
  });

  test('posts logout with bearer token and removes local token', () async {
    final tokenStore = _MemoryTokenStore();
    final client = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      tokenStorage: tokenStore,
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/logout');
        expect(request.headers['Authorization'], 'Bearer test-jwt');
        return http.Response('{"success":true}', 200);
      }),
    );
    final service = AuthService(
      apiClient: client,
      tokenStorage: tokenStore,
    );

    await service.logout();

    expect(tokenStore.token, isNull);
    expect(service.currentUser, isNull);
  });

  test('removes local token when the logout endpoint fails', () async {
    final tokenStore = _MemoryTokenStore();
    final client = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      tokenStorage: tokenStore,
      client: MockClient(
        (_) async => http.Response(
          '{"success":false,"message":"Server tidak aktif."}',
          503,
        ),
      ),
    );
    final service = AuthService(
      apiClient: client,
      tokenStorage: tokenStore,
    );

    await expectLater(
      service.logout(),
      throwsA(isA<ApiException>()),
    );
    expect(tokenStore.token, isNull);
    expect(service.currentUser, isNull);
  });
}
