import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  String? _token;
  Map<String, dynamic>? _userData;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  @override
  AuthUser get currentUser => _toUser(_userData ?? const {});

  @override
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  @override
  Future<void> restoreSession() async {
    final (token, userData) = await _local.readSession();
    _token = token;
    _userData = userData;
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final response = await _remote.register(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      password: password,
    );
    final (token, user) = _credentialsFrom(response, 'pendaftaran');
    user['phone'] = phone.trim();
    await _saveSession(token, user);
  }

  @override
  Future<void> login(String email, String password) async {
    final response = await _remote.login(
      email: email.trim().toLowerCase(),
      password: password,
    );
    final (token, user) = _credentialsFrom(response, 'login');
    await _saveSession(token, user);
  }

  @override
  Future<void> loadProfile() async {
    final token = _token;
    if (token == null || token.isEmpty) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    final response = await _remote.loadProfile(token);
    final data = response['data'];
    if (data is! Map || data['user'] is! Map) {
      throw Exception('Data profil dari server tidak valid.');
    }

    final user = Map<String, dynamic>.from(data['user'] as Map);
    user['phone'] ??= currentUser.phone;
    await _saveSession(token, user);
  }

  @override
  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    _userData ??= <String, dynamic>{};
    _userData!
      ..['name'] = name.trim()
      ..['email'] = email.trim().toLowerCase()
      ..['phone'] = phone.trim();
    await _local.saveUser(_userData!);
  }

  @override
  Future<void> logout() async {
    final token = _token;
    try {
      if (token != null && token.isNotEmpty) await _remote.logout(token);
    } finally {
      _token = null;
      _userData = null;
      await _local.clearSession();
    }
  }

  Future<void> _saveSession(String token, Map<String, dynamic> user) async {
    _token = token;
    _userData = user;
    await _local.saveSession(token, user);
  }

  (String, Map<String, dynamic>) _credentialsFrom(
    Map<String, dynamic> response,
    String operation,
  ) {
    final data = response['data'];
    if (data is! Map) {
      throw Exception('Respons $operation dari server tidak valid.');
    }

    final token = data['token'];
    final user = data['user'];
    if (token is! String || user is! Map) {
      throw Exception('Token atau data pengguna tidak ditemukan.');
    }

    return (token, Map<String, dynamic>.from(user));
  }

  AuthUser _toUser(Map<String, dynamic> data) => AuthUser(
        name: data['name']?.toString() ?? 'Pengunjung',
        email: data['email']?.toString() ?? '',
        phone: data['phone']?.toString() ?? '',
      );
}
