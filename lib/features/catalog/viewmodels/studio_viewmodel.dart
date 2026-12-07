import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/studio.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';

class StudioViewModel {
  StudioViewModel({
    required this.artisanName,
    required CatalogRepository catalog,
    required WorkshopRepository workshops,
    this.selectedProduct,
  })  : _catalog = catalog,
        _workshops = workshops;

  final String artisanName;
  final Product? selectedProduct;
  final CatalogRepository _catalog;
  final WorkshopRepository _workshops;

  Studio get studio => _catalog.studioOf(artisanName);

  List<Product> get products => _catalog.productsOf(artisanName);

  double get rating {
    final list = products;

    if (list.isEmpty) return selectedProduct?.rating ?? 0;

    final total = list.fold<int>(0, (t, p) => t + p.ratingCount);
    if (total == 0) return list.first.rating;

    final weighted =
        list.fold<double>(0, (t, p) => t + p.rating * p.ratingCount);

    return weighted / total;
  }

  int get reviewCount => products.fold<int>(0, (t, p) => t + p.ratingCount);

  String get ratingText => reviewCount == 0
      ? 'Penilaian belum tersedia'
      : '${rating.toStringAsFixed(1)} ($reviewCount ulasan)';

  Product? get contactProduct =>
      selectedProduct ?? (products.isNotEmpty ? products.first : null);

  /// Workshop milik studio ini, atau null kalau studio belum punya.
  Workshop? get workshop {
    final id = studio.workshopId;
    if (id == null) return null;

    for (final w in _workshops.workshops) {
      if (w.id == id) return w;
    }
    return null;
  }

  String get shareText =>
      '${studio.displayName} - Kampung Keramik Dinoyo, Malang';

  Future<void> copyInfo() async {
    await Clipboard.setData(ClipboardData(text: shareText));
  }

  /// Membuka lokasi di Google Maps. true kalau berhasil dibuka.
  Future<bool> openMap() async {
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
}
