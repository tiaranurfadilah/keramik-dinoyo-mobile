import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';
import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';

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
    required CatalogRepository catalog,
  })  : _auth = auth,
        _workshops = workshops,
        _catalog = catalog {
    unawaited(loadFeaturedProducts());
  }

  final AuthRepository _auth;
  final WorkshopRepository _workshops;
  final CatalogRepository _catalog;
  bool _disposed = false;
  bool _isLoadingProducts = true;
  String? _productsError;
  List<Product> _products = const [];

  String get firstName => _auth.firstName;
  bool get isLoadingProducts => _isLoadingProducts;
  String? get productsError => _productsError;
  List<Product> get products => _products;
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

  Future<void> loadFeaturedProducts() async {
    _isLoadingProducts = true;
    _productsError = null;
    notifyListeners();
    try {
      final page = await _catalog.fetchProducts(limit: 4);
      _products = page.products;
    } on ApiException catch (error) {
      _productsError = error.message;
    } finally {
      _isLoadingProducts = false;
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
