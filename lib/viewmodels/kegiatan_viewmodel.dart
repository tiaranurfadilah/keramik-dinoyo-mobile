import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models/workshop.dart';
import '../data/repositories/workshop_repository.dart';

class KegiatanViewModel extends ChangeNotifier {
  KegiatanViewModel(this._repository) {
    _repository.addListener(notifyListeners);
  }

  final WorkshopRepository _repository;
  bool _disposed = false;

  List<Workshop> get workshops => _repository.workshops;
  Tour get tour => _repository.tour;
  int get myReviewCount => _repository.reviews.length;

  /// Dipanggil saat kembali dari layar lain.
  void refresh() => notifyListeners();

  /// Membuka rute kampung di Google Maps. true kalau berhasil dibuka.
  Future<bool> openTourRoute() async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': 'Kampung Keramik Dinoyo Malang',
    });

    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.removeListener(notifyListeners);
    super.dispose();
  }
}
