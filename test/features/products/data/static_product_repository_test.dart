import 'package:flutter_test/flutter_test.dart';

import 'package:keramik_dinoyo_mobile/features/products/data/repositories/static_product_repository.dart';

void main() {
  test('returns the local product catalog', () {
    final products = StaticProductRepository().getProducts();

    expect(products, hasLength(4));
    expect(products.map((product) => product.name), contains('Mug Dinoyo'));
  });
}
