import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keramik_dinoyo_mobile/config/api_config.dart';

void main() {
  group('ApiConfig URL validation', () {
    test('accepts iOS Simulator development URL', () {
      expect(
        ApiConfig.isValidBaseUrl('http://127.0.0.1:5050/api'),
        isTrue,
      );
    });

    test('accepts Android Emulator development URL', () {
      expect(
        ApiConfig.isValidBaseUrl('http://10.0.2.2:5050/api'),
        isTrue,
      );
    });

    test('accepts a physical-device LAN development URL', () {
      expect(
        ApiConfig.isValidBaseUrl('http://192.168.1.10:5050/api'),
        isTrue,
      );
    });

    test('requires HTTPS for production URLs', () {
      expect(
        ApiConfig.isValidBaseUrl(
          'https://backend.example.com/api',
          requireHttps: true,
        ),
        isTrue,
      );
      expect(
        ApiConfig.isValidBaseUrl(
          'http://backend.example.com/api',
          requireHttps: true,
        ),
        isFalse,
      );
    });

    test('rejects missing or incorrect API suffix and URL components', () {
      expect(ApiConfig.isValidBaseUrl('http://127.0.0.1:5050'), isFalse);
      expect(ApiConfig.isValidBaseUrl('http://127.0.0.1:5050/api/v1'), isFalse);
      expect(ApiConfig.isValidBaseUrl('ftp://127.0.0.1:5050/api'), isFalse);
      expect(ApiConfig.isValidBaseUrl('http://user@127.0.0.1:5050/api'), isFalse);
      expect(ApiConfig.isValidBaseUrl('http://127.0.0.1:5050/api?x=1'), isFalse);
    });
  });

  test('uses environment-appropriate default API configuration', () {
    if (kDebugMode) {
      expect(ApiConfig.environment, 'dev');
      final expected = defaultTargetPlatform == TargetPlatform.android
          ? 'http://10.0.2.2:5050/api'
          : 'http://127.0.0.1:5050/api';
      expect(ApiConfig.baseUrl, expected);
    } else {
      expect(ApiConfig.environment, 'prod');
      expect(ApiConfig.baseUrl, contains('up.railway.app/api'));
    }
  });
}
