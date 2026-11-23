import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';

abstract interface class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> delete();
}

class TokenStorage implements TokenStore {
  TokenStorage._();

  static final TokenStorage instance = TokenStorage._();
  static const _tokenKey = 'auth_token';
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _tokenKey);
    } on PlatformException {
      throw const ApiException('Token sesi tidak dapat dibaca dengan aman.');
    }
  }

  @override
  Future<void> write(String token) async {
    try {
      await _storage.write(key: _tokenKey, value: token);
    } on PlatformException {
      throw const ApiException('Token sesi tidak dapat disimpan dengan aman.');
    }
  }

  @override
  Future<void> delete() async {
    try {
      await _storage.delete(key: _tokenKey);
    } on PlatformException {
      throw const ApiException('Token sesi tidak dapat dihapus.');
    }
  }
}
