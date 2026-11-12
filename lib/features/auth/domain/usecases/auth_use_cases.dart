import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class AuthUseCases {
  final AuthRepository _repository;

  const AuthUseCases(this._repository);

  AuthUser get currentUser => _repository.currentUser;
  bool get isLoggedIn => _repository.isLoggedIn;

  Future<void> restoreSession() => _repository.restoreSession();

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) =>
      _repository.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );

  Future<void> login(String email, String password) =>
      _repository.login(email, password);

  Future<void> loadProfile() => _repository.loadProfile();

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) =>
      _repository.updateProfile(name: name, email: email, phone: phone);

  Future<void> logout() => _repository.logout();
}
