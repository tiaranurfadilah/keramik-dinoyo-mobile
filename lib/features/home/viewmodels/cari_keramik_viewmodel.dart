import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product_category.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';

class CariKeramikViewModel extends ChangeNotifier {
  CariKeramikViewModel(this._catalog) {
    load();
  }

  static const List<String> budgetLabels = [
    'Semua anggaran',
    'Di bawah 100 rb',
    '100 rb - 250 rb',
    'Di atas 250 rb',
  ];

  static const _searchLimit = 100;
  final CatalogRepository _catalog;
  List<Product> _products = const [];
  List<ProductCategory> _categories = const [];
  String? _category;
  String? _categoryId;
  int _budget = 0;
  bool _isLoading = true;
  String? _error;

  String? get category => _category;
  int get budget => _budget;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<String> get categories =>
      _categories.map((category) => category.name).toList(growable: false);

  List<Product> get results => _products
      .where((product) => _fits(product.price))
      .toList(growable: false);

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _categories = await _catalog.fetchCategories();
      final result = await _catalog.fetchProducts(
        limit: _searchLimit,
        categoryId: _categoryId,
      );
      _products = result.products;
    } on ApiException catch (error) {
      _error = error.message;
      _products = const [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool _fits(int price) {
    switch (_budget) {
      case 1:
        return price < 100000;
      case 2:
        return price >= 100000 && price <= 250000;
      case 3:
        return price > 250000;
      default:
        return true;
    }
  }

  Future<void> selectCategory(String? value) async {
    _category = value;
    final matches = _categories.where((category) => category.name == value);
    _categoryId = value == null || matches.isEmpty ? null : matches.first.id;
    await load();
  }

  void selectBudget(int index) {
    _budget = index;
    notifyListeners();
  }
}
