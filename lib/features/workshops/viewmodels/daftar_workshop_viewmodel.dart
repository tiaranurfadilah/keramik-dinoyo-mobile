import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';

class DaftarWorkshopViewModel extends ChangeNotifier {
  DaftarWorkshopViewModel({
    required this.workshop,
  }) : dates = _nextDays(3);

  final Workshop workshop;

  /// Tiga hari ke depan yang bisa dipilih.
  final List<DateTime> dates;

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
    if (index < 0 || index >= dates.length) return;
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

  /// Ambil angka saja, buang awalan 0 atau 62.
  static String digitsOf(String raw) {
    var d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('62')) d = d.substring(2);
    if (d.startsWith('0')) d = d.substring(1);
    return d;
  }

  /// Normalisasi nomor WhatsApp pengrajin menjadi format internasional.
  static String normalizeRecipient(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    } else if (!digits.startsWith('62')) {
      digits = '62$digits';
    }

    return digits;
  }

  String? validateName(String? value) {
    if (value == null || value.trim().length < 3) {
      return 'Nama minimal 3 huruf';
    }
    return null;
  }

  String? validatePhone(String? value) {
    final d = digitsOf(value ?? '');
    if (d.length < 9 || d.length > 12) {
      return 'Nomor WhatsApp tidak valid';
    }
    return null;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  /// Membuka WhatsApp pengrajin dengan pesan pendaftaran yang sudah diisi.
  /// Tidak menyimpan pendaftaran ke database.
  Future<bool> sendToWhatsApp({
    required String name,
    required String phone,
    required String note,
  }) async {
    if (_saving) return false;

    final recipient = normalizeRecipient(workshop.whatsapp);

    if (recipient.length < 10 || recipient.length > 15) {
      _error = 'Nomor WhatsApp pengrajin belum tersedia atau tidak valid.';
      notifyListeners();
      return false;
    }

    _saving = true;
    _error = '';
    notifyListeners();

    try {
      final message = StringBuffer()
        ..writeln('Halo, saya ingin mendaftar lokakarya:')
        ..writeln()
        ..writeln('Nama Lokakarya: ${workshop.title}')
        ..writeln('Nama Peserta: ${name.trim()}')
        ..writeln('Nomor WhatsApp: 62${digitsOf(phone)}')
        ..writeln('Tanggal Kunjungan: ${_formatDate(selectedDate)}')
        ..writeln('Jumlah Peserta: $_count orang');

      if (workshop.price > 0) {
        message.writeln('Total Estimasi: Rp$total');
      }

      if (note.trim().isNotEmpty) {
        message
          ..writeln()
          ..writeln('Catatan: ${note.trim()}');
      }

      message
        ..writeln()
        ..write('Mohon informasi ketersediaan jadwal. Terima kasih.');

      final uri = Uri.https(
        'wa.me',
        '/$recipient',
        {'text': message.toString()},
      );

      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        _error = 'WhatsApp tidak dapat dibuka. Coba lagi.';
      }

      return opened;
    } catch (_) {
      _error = 'Gagal membuka WhatsApp. Periksa koneksi dan coba lagi.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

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
