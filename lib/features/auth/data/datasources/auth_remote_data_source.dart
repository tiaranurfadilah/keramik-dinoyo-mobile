import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_service.dart';

class AuthRemoteDataSource {
  final ApiService _api;

  const AuthRemoteDataSource(this._api);

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _api.post(
        ApiConstants.register,
        body: {'name': name, 'email': email, 'password': password},
      );

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) =>
      _api.post(
        ApiConstants.login,
        body: {'email': email, 'password': password},
      );

  Future<Map<String, dynamic>> loadProfile(String token) =>
      _api.get(ApiConstants.me, token: token);

  Future<void> logout(String token) async {
    await _api.post(ApiConstants.logout, token: token);
  }
}
