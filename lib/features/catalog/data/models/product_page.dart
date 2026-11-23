import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';

class ProductPage {
  const ProductPage({
    required this.products,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<Product> products;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory ProductPage.fromJson(Object? value) {
    if (value is! Map<String, dynamic> || value['success'] != true) {
      throw const ApiException(
          'Format daftar produk dari backend tidak valid.');
    }

    final rawProducts = value['data'];
    final rawPagination = value['pagination'];
    if (rawProducts is! List || rawPagination is! Map<String, dynamic>) {
      throw const ApiException('Respons daftar produk tidak lengkap.');
    }

    final products = rawProducts.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const ApiException('Format salah satu produk tidak valid.');
      }
      try {
        return Product.fromJson(item);
      } on FormatException catch (error) {
        throw ApiException(error.message);
      }
    }).toList(growable: false);

    int paginationValue(String key) {
      final raw = rawPagination[key];
      final parsed = raw is num ? raw.toInt() : int.tryParse('$raw');
      if (parsed == null || parsed < 0) {
        throw ApiException('Metadata pagination "$key" tidak valid.');
      }
      return parsed;
    }

    return ProductPage(
      products: products,
      page: paginationValue('page'),
      limit: paginationValue('limit'),
      total: paginationValue('total'),
      totalPages: paginationValue('totalPages'),
    );
  }
}
