import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';

class WorkshopSayaViewModel extends ChangeNotifier {
  WorkshopSayaViewModel(this._repository) {
    _repository.addListener(notifyListeners);
  }

  final WorkshopRepository _repository;
  bool _disposed = false;

  /// Pendaftaran milik pengguna, terbaru di atas.
  List<Registration> get items => _repository.registrations.reversed.toList();

  bool isUpcoming(Registration r) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return !r.visitDate.isBefore(today);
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
