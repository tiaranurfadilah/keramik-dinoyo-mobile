import '../../services/auth_service.dart';

// Pintu akses data akun. ViewModel hanya bicara ke sini, bukan ke AuthService.
class AuthRepository {
  AuthRepository({AuthService? service})
      : _service = service ?? AuthService.instance;

  final AuthService _service;

  String get name => _service.currentName;
  String get firstName => _service.firstName;
  String get email => _service.currentEmail;
  String get phone => _service.currentPhone;

  /// Mengembalikan pesan galat, atau null kalau berhasil.
  Future<String?> login(String email, String password) async {
    return _service.login(email, password);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    _service.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
    );
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    _service.updateProfile(name: name, email: email, phone: phone);
  }

  Future<void> logout() async {
    _service.logout();
  }
}
