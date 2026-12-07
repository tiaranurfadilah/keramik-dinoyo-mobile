import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';

class AccountSettingsViewModel extends ChangeNotifier {
  AccountSettingsViewModel(this._auth);

  final AuthRepository _auth;

  // Hanya tersimpan di memori aplikasi.
  bool _notifications = true;
  Uint8List? _profilePhoto;

  bool get notificationsEnabled => _notifications;
  Uint8List? get profilePhoto => _profilePhoto;

  String get name {
    final value = _auth.name.trim();
    return value.isEmpty ? 'Pengunjung' : value;
  }

  String get email =>
      _auth.email.isEmpty ? 'Alamat email belum ditambahkan' : _auth.email;

  String get initial => name[0].toUpperCase();

  // Isi awal formulir edit profil.
  String get rawName => _auth.name;
  String get rawEmail => _auth.email;
  String get rawPhone => _auth.phone;

  void setNotifications(bool value) {
    _notifications = value;
    notifyListeners();
  }

  String? validateName(String? value) =>
      value == null || value.trim().isEmpty ? 'Nama wajib diisi.' : null;

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat email wajib diisi.';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Format alamat email tidak valid.';
    }

    return null;
  }

  String? validatePhone(String? value) =>
      value == null || value.trim().isEmpty
          ? 'Nomor WhatsApp wajib diisi.'
          : null;

  void setProfilePhoto(Uint8List photo) {
    _profilePhoto = photo;
    notifyListeners();
  }

  Future<void> saveProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    await _auth.updateProfile(name: name, email: email, phone: phone);
    notifyListeners();
  }

  Future<void> logout() async {
    await _auth.logout();
  }
}
