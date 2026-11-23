import 'package:keramik_dinoyo_mobile/features/auth/data/services/auth_service.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';

class AuthRepository {
  AuthRepository({AuthService? service})
      : _service = service ?? AuthService.instance;

  final AuthService _service;

  String get name => _service.currentName;
  String get firstName => _service.firstName;
  String get email => _service.currentEmail;
  String get phone => _service.currentPhone;

  Future<bool> restoreSession() => _service.restoreSession();

  /// Mengembalikan pesan galat, atau null kalau berhasil.
  Future<String?> login(String email, String password) async {
    try {
      await _service.login(email, password);
      return null;
    } on ApiException catch (error) {
      return error.message;
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      await _service.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      return null;
    } on ApiException catch (error) {
      return error.message;
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    _service.updateProfile(name: name, email: email, phone: phone);
  }

  Future<void> logout() async {
    await _service.logout();
  }
}
