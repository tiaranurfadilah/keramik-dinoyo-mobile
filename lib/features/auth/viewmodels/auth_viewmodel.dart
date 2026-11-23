import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;

  bool _loading = false;
  String? _error;

  bool get isLoading => _loading;
  String? get error => _error;

  String get name => _repository.name;
  String get firstName => _repository.firstName;
  String get email => _repository.email;
  String get phone => _repository.phone;

  /// true kalau berhasil. Kalau gagal, pesannya ada di [error].
  Future<bool> login(String email, String password) async {
    if (_loading) return false;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final message = await _repository.login(email, password);
      _error = message;
      return message == null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final message = await _repository.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      _error = message;
      return message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    await _repository.updateProfile(name: name, email: email, phone: phone);
    notifyListeners();
  }

  Future<void> logout() async {
    await _repository.logout();
    notifyListeners();
  }
}
