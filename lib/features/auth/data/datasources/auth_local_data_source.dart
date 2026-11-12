import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AuthLocalDataSource {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  Future<(String?, Map<String, dynamic>?)> readSession() async {
    final preferences = await SharedPreferences.getInstance();
    final token = preferences.getString(_tokenKey);
    final userJson = preferences.getString(_userKey);

    if (userJson == null || userJson.isEmpty) return (token, null);

    try {
      final decoded = jsonDecode(userJson);
      if (decoded is Map) return (token, Map<String, dynamic>.from(decoded));
    } on FormatException {
      return (token, null);
    }

    return (token, null);
  }

  Future<void> saveSession(
    String token,
    Map<String, dynamic> user,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_tokenKey, token);
    await preferences.setString(_userKey, jsonEncode(user));
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_userKey, jsonEncode(user));
  }

  Future<void> clearSession() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_tokenKey);
    await preferences.remove(_userKey);
  }
}
