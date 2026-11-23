import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/studio.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';

enum SpecKind { category, stock, shop, availability }

class ProductSpec {
  final SpecKind kind;
  final String label;
  final String value;

  const ProductSpec(this.kind, this.label, this.value);
}

class ProductDetailViewModel {
  ProductDetailViewModel({
    required this.product,
    required CatalogRepository catalog,
  }) : studio = catalog.studioOf(product.shopName);

  final Product product;
  final Studio studio;

  String get priceText => formatRupiah(product.price);

  String get ratingText =>
      product.rating > 0 ? product.rating.toStringAsFixed(1) : 'Belum diulas';

  String get appreciationText => product.ratingCount > 0
      ? '${product.ratingCount} apresiasi'
      : 'Belum ada ulasan';

  String get badgeText =>
      product.limitedBatch ? 'Batch terbatas' : 'Karya lokal';

  String get tagline => 'Karya keramik dari pengrajin lokal Dinoyo.';

  List<ProductSpec> get specs => [
        ProductSpec(SpecKind.category, 'Kategori', product.category),
        ProductSpec(SpecKind.stock, 'Stok', '${product.stock}'),
        ProductSpec(SpecKind.shop, 'Toko', product.shopName),
        ProductSpec(
          SpecKind.availability,
          'Ketersediaan',
          product.stock > 0 ? 'Tersedia' : 'Stok habis',
        ),
      ];
}
