import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  AuthUser get currentUser;
  bool get isLoggedIn;

  Future<void> restoreSession();
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  });
  Future<void> login(String email, String password);
  Future<void> loadProfile();
  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  });
  Future<void> logout();
}
