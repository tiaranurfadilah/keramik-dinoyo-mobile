import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';

class DaftarWorkshopViewModel extends ChangeNotifier {
  DaftarWorkshopViewModel({
    required this.workshop,
    required WorkshopRepository repository,
  })  : _repository = repository,
        dates = _nextDays(3);

  final Workshop workshop;
  final WorkshopRepository _repository;

  /// Tiga hari ke depan yang bisa dipilih.
  final List<DateTime> dates;

  static const List<String> slotInfo = ['Tersedia', 'Sisa 3 slot', 'Tersedia'];

  int _dateIndex = 0;
  int _count = 1;
  bool _saving = false;
  String _error = '';
  bool _disposed = false;

  int get dateIndex => _dateIndex;
  int get count => _count;
  bool get isSaving => _saving;
  String get error => _error;

  DateTime get selectedDate => dates[_dateIndex];
  int get total => workshop.price * _count;
  bool get canDecrease => _count > 1;
  bool get canIncrease => _count < workshop.capacity;

  static List<DateTime> _nextDays(int n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(n, (i) => today.add(Duration(days: i + 1)));
  }

  void selectDate(int index) {
    _dateIndex = index;
    notifyListeners();
  }

  void increase() {
    if (!canIncrease) return;
    _count++;
    notifyListeners();
  }

  void decrease() {
    if (!canDecrease) return;
    _count--;
    notifyListeners();
  }

  // Ambil angka saja, buang awalan 0 atau 62.
  static String digitsOf(String raw) {
    var d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('62')) d = d.substring(2);
    if (d.startsWith('0')) d = d.substring(1);
    return d;
  }

  String? validateName(String? value) {
    if (value == null || value.trim().length < 3) {
      return 'Nama minimal 3 huruf';
    }
    return null;
  }

  String? validatePhone(String? value) {
    final d = digitsOf(value ?? '');
    if (d.length < 9 || d.length > 12) return 'Nomor WhatsApp tidak valid';
    return null;
  }

  /// true kalau pendaftaran tercatat. Kalau gagal, pesannya ada di [error].
  Future<bool> submit({
    required String name,
    required String phone,
    required String note,
  }) async {
    if (_saving) return false;

    _saving = true;
    _error = '';
    notifyListeners();

    try {
      await _repository.registerWorkshop(
        Registration(
          workshopId: workshop.id,
          workshopTitle: workshop.title,
          visitDate: selectedDate,
          participants: _count,
          name: name.trim(),
          phone: '62${digitsOf(phone)}',
          note: note.trim(),
          total: total,
          createdAt: DateTime.now(),
        ),
      );

      _saving = false;
      notifyListeners();
      return true;
    } catch (_) {
      _saving = false;
      _error = 'Pendaftaran gagal. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  // Layar bisa ditutup saat proses berjalan, jadi jangan memberi tahu pendengar
  // yang sudah tidak ada.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
