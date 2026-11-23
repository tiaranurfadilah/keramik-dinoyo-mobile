import 'package:flutter_test/flutter_test.dart';

import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product_page.dart';

void main() {
  test('parses backend product and pagination fields', () {
    final page = ProductPage.fromJson({
      'success': true,
      'data': [
        {
          'id': 42,
          'name': 'Mug Dinoyo',
          'category_id': 3,
          'price': '75000.00',
          'stock': 5,
          'image': 'https://example.test/mug.png',
          'description': 'Keramik handmade',
          'shop': {'id': 1, 'name': 'Studio Dinoyo'},
          'category': {'id': 3, 'name': 'Stoneware'},
        },
      ],
      'pagination': {
        'total': 507,
        'page': 2,
        'limit': 20,
        'totalPages': 26,
      },
    });

    expect(page.page, 2);
    expect(page.limit, 20);
    expect(page.totalPages, 26);
    expect(page.products.single.id, '42');
    expect(page.products.single.category, 'Stoneware');
    expect(page.products.single.shopName, 'Studio Dinoyo');
    expect(page.products.single.stock, 5);
    expect(page.products.single.price, 75000);
  });

  test('rejects product responses without pagination metadata', () {
    expect(
      () => ProductPage.fromJson({
        'success': true,
        'data': [],
      }),
      throwsA(isA<Exception>()),
    );
  });
}
