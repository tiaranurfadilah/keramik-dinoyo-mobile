import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required AuthRepository auth,
    required WorkshopRepository workshops,
  })  : _auth = auth,
        _workshops = workshops {
    // Hitungan workshop dan ulasan ikut berubah saat ada data baru.
    _workshops.addListener(notifyListeners);
  }

  final AuthRepository _auth;
  final WorkshopRepository _workshops;
  bool _disposed = false;

  String get name {
    final value = _auth.name.trim();
    return value.isEmpty ? 'Pengunjung' : value;
  }

  String get email =>
      _auth.email.isEmpty ? 'Alamat email belum ditambahkan' : _auth.email;

  String get initial => name[0].toUpperCase();

  int get registrationCount => _workshops.registrations.length;

  /// Pendaftaran yang tanggal kunjungannya hari ini atau sesudahnya.
  int get upcomingCount {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _workshops.registrations
        .where((r) => !r.visitDate.isBefore(today))
        .length;
  }

  int get reviewCount => _workshops.reviews.length;

  String get workshopSubtitle => registrationCount == 0
      ? 'Belum ada lokakarya terdaftar'
      : '$registrationCount pendaftaran';

  String get workshopBadge => '$upcomingCount Aktif';

  String get reviewSubtitle =>
      reviewCount == 0 ? 'Belum ada ulasan' : '$reviewCount ulasan terkirim';

  String get reviewBadge => '$reviewCount Ulasan';

  Future<void> logout() async {
    await _auth.logout();
  }

  /// Dipanggil saat kembali dari layar lain (misalnya Pengaturan Akun).
  void refresh() => notifyListeners();

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _workshops.removeListener(notifyListeners);
    super.dispose();
  }
}
