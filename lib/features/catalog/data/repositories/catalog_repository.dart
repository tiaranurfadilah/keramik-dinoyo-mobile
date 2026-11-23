import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product_category.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product_page.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/studio.dart';

class CatalogRepository {
  CatalogRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  static final CatalogRepository instance = CatalogRepository();

  final ApiClient _apiClient;
  List<Product> _products = const [];
  List<Studio> _studios = const [];

  List<Product> get allProducts => List.unmodifiable(_products);

  List<Studio> get studios => List.unmodifiable(_studios);

  List<Product> productsOf(String studioName) => _products
      .where((product) => product.shopName == studioName)
      .toList(growable: false);

  Future<ProductPage> fetchProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
    String? shopId,
  }) async {
    final response = await _apiClient.get(
      '/products',
      queryParameters: {
        'page': page,
        'limit': limit,
        'search': search,
        'category_id': categoryId,
        'shop_id': shopId,
        'status': 'active',
      },
    );
    final productPage = ProductPage.fromJson(response);
    _products = productPage.products;
    return productPage;
  }

  Future<Product> fetchProduct(String id) async {
    final response = await _apiClient.get('/products/$id');
    if (response is! Map<String, dynamic> ||
        response['success'] != true ||
        response['data'] is! Map<String, dynamic>) {
      throw const ApiException(
          'Format detail produk dari backend tidak valid.');
    }

    try {
      return Product.fromJson(response['data'] as Map<String, dynamic>);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<List<ProductCategory>> fetchCategories() async {
    final response = await _apiClient.get('/categories');
    if (response is! Map<String, dynamic> ||
        response['success'] != true ||
        response['data'] is! List) {
      throw const ApiException(
        'Format daftar kategori dari backend tidak valid.',
      );
    }
    return (response['data'] as List).map((item) {
      if (item is! Map<String, dynamic>) {
        throw const ApiException('Format salah satu kategori tidak valid.');
      }
      try {
        return ProductCategory.fromJson(item);
      } on FormatException catch (error) {
        throw ApiException(error.message);
      }
    }).toList(growable: false);
  }

  Future<List<Studio>> fetchShops() async {
    final response = await _apiClient.get('/shops');
    if (response is! Map<String, dynamic> ||
        response['success'] != true ||
        response['data'] is! List) {
      throw const ApiException('Format daftar toko dari backend tidak valid.');
    }

    _studios = (response['data'] as List).map((item) {
      if (item is! Map<String, dynamic>) {
        throw const ApiException('Format salah satu toko tidak valid.');
      }
      try {
        return Studio.fromJson(item);
      } on FormatException catch (error) {
        throw ApiException(error.message);
      }
    }).toList(growable: false);
    return _studios;
  }

  Studio studioOf(String name) {
    for (final s in _studios) {
      if (s.name == name) return s;
    }
    return Studio.basic(name);
  }
}
