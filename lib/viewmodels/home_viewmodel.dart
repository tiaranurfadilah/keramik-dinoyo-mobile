import 'package:flutter/foundation.dart';

import '../data/models/workshop.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/workshop_repository.dart';
import '../utils/formatters.dart' show tanggalSingkat;

enum NoticeKind { registration, review }

class HomeNotice {
  final NoticeKind kind;
  final String title;
  final String text;

  const HomeNotice({
    required this.kind,
    required this.title,
    required this.text,
  });
}

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required AuthRepository auth,
    required WorkshopRepository workshops,
  })  : _auth = auth,
        _workshops = workshops;

  final AuthRepository _auth;
  final WorkshopRepository _workshops;
  bool _disposed = false;

  String get firstName => _auth.firstName;
  List<Workshop> get workshops => _workshops.workshops;
  Tour get tour => _workshops.tour;
  List<Review> get myReviews => _workshops.reviews;

  int get reviewCount {
    var count = tour.reviewCount;
    for (final w in workshops) {
      count += w.reviewCount;
    }
    return count;
  }

  double get averageRating {
    var total = tour.rating * tour.reviewCount;
    var count = tour.reviewCount;

    for (final w in workshops) {
      total += w.rating * w.reviewCount;
      count += w.reviewCount;
    }

    return count == 0 ? 0.0 : total / count;
  }

  /// Pendaftaran dan ulasan yang sudah dikirim pengguna, terbaru di atas.
  List<HomeNotice> get notices {
    final out = <HomeNotice>[];

    for (final r in _workshops.registrations.reversed) {
      out.add(
        HomeNotice(
          kind: NoticeKind.registration,
          title: 'Pendaftaran tercatat',
          text:
              '${r.workshopTitle} \u00B7 ${tanggalSingkat(r.visitDate)} \u00B7 ${r.participants} peserta',
        ),
      );
    }

    for (final v in _workshops.reviews) {
      out.add(
        HomeNotice(
          kind: NoticeKind.review,
          title: 'Ulasan terkirim',
          text: v.target,
        ),
      );
    }

    return out;
  }

  /// Dipanggil saat kembali dari layar lain, supaya data di Home ikut segar.
  void refresh() => notifyListeners();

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
