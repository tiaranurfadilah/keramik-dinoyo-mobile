
import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/core/storage/token_storage.dart';

class AuthService {
  AuthService({ApiClient? apiClient, TokenStore? tokenStorage})
      : _apiClient = apiClient ?? ApiClient.instance,
        _tokenStorage = tokenStorage ?? TokenStorage.instance;

  static final AuthService instance = AuthService();

  final ApiClient _apiClient;
  final TokenStore _tokenStorage;

  String currentName = 'Pengunjung';
  String currentEmail = '';
  String currentPhone = '';
  Map<String, Object?>? currentUser;

  String get firstName {
    final parts = currentName.trim().split(RegExp(r'\s+'));

    return parts.isEmpty || parts.first.isEmpty
        ? 'Pengunjung'
        : parts.first;
  }

  // LOGIN KHUSUS CUSTOMER MOBILE
  Future<void> login(String email, String password) async {
    final response = await _apiClient.post(
      '/customer/login',
      body: {
        'email': email.trim(),
        'password': password,
      },
    );

    await _saveSession(response);
  }

  // MEMULIHKAN SESSION CUSTOMER
  Future<bool> restoreSession() async {
    final token = await _tokenStorage.read();

    if (token == null || token.isEmpty) {
      return false;
    }

    try {
      final response = await _apiClient.get('/customer/me');

      if (response is! Map<String, dynamic> ||
          response['success'] != true ||
          response['data'] is! Map<String, dynamic> ||
          (response['data'] as Map<String, dynamic>)['user']
              is! Map<String, dynamic>) {
        throw const ApiException(
          'Format respons profil dari backend tidak valid.',
        );
      }

      final data = response['data'] as Map<String, dynamic>;
      final user = data['user'];

      _applyUser(user);

      return true;
    } on ApiException catch (error) {
      if (error.statusCode == 401 ||
          error.statusCode == 403 ||
          error.statusCode == 404) {
        await _clearLocalSession();
        return false;
      }

      rethrow;
    }
  }

  // REGISTER CUSTOMER
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final response = await _apiClient.post(
      '/register',
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      },
    );

    await _saveSession(response);
  }

  // SIMPAN TOKEN DAN DATA USER
  Future<void> _saveSession(Object? response) async {
    if (response is! Map<String, dynamic> ||
        response['success'] != true ||
        response['data'] is! Map<String, dynamic>) {
      throw const ApiException(
        'Format respons autentikasi dari backend tidak valid.',
      );
    }

    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'];
    final user = data['user'];

    if (token is! String ||
        token.isEmpty ||
        user is! Map<String, dynamic> ||
        user['name'] is! String ||
        user['email'] is! String) {
      throw const ApiException(
        'Respons autentikasi tidak berisi sesi pengguna.',
      );
    }

    await _tokenStorage.write(token);

    _applyUser(user);
  }

  // MEMASANG DATA USER
  void _applyUser(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['name'] is! String ||
        value['email'] is! String) {
      throw const ApiException(
        'Respons backend tidak berisi data pengguna.',
      );
    }

    currentName = value['name'] as String;
    currentEmail = value['email'] as String;
    currentPhone = '';
    currentUser = Map<String, Object?>.from(value);
  }

  // UPDATE PROFIL LOKAL
  void updateProfile({
    required String name,
    required String email,
    required String phone,
  }) {
    currentName = name.trim();
    currentEmail = email.trim().toLowerCase();
    currentPhone = phone.trim();
  }

  // LOGOUT CUSTOMER
  Future<void> logout() async {
    ApiException? logoutError;

    try {
      await _apiClient.post('/logout');
    } on ApiException catch (error) {
      if (error.statusCode != 401) {
        logoutError = error;
      }
    } finally {
      await _clearLocalSession();
    }

    if (logoutError != null) {
      throw logoutError;
    }
  }

  // HAPUS SESSION LOKAL
  Future<void> _clearLocalSession() async {
    try {
      await _tokenStorage.delete();
    } finally {
      currentName = 'Pengunjung';
      currentEmail = '';
      currentPhone = '';
      currentUser = null;
    }
  }
}
