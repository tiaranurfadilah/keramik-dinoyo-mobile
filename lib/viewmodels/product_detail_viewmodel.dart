import '../data/dummy_data.dart';
import '../data/models/studio.dart';
import '../data/repositories/catalog_repository.dart';

enum SpecKind { material, capacity, finishing, character }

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

  String get ratingText => product.rating.toStringAsFixed(1);

  String get appreciationText => '${product.ratingCount} apresiasi';

  String get badgeText => product.limitedBatch ? 'Batch terbatas' : 'Karya lokal';

  String get tagline => product.name == 'Mug Dinoyo'
      ? 'Dibuat dengan teknik handmade oleh pengrajin lokal Dinoyo.'
      : 'Dibuat dengan teliti oleh pengrajin lokal Dinoyo.';

  List<ProductSpec> get specs => [
        ProductSpec(SpecKind.material, 'Material', product.material),
        ProductSpec(SpecKind.capacity, 'Kapasitas', product.capacity),
        ProductSpec(SpecKind.finishing, 'Finishing', product.finishing),
        ProductSpec(SpecKind.character, 'Karakter', product.character),
      ];
}
