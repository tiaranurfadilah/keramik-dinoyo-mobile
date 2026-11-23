import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product_category.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/studio.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';

enum ExploreFilter { all, products, studios }

class ExploreViewModel extends ChangeNotifier {
  ExploreViewModel(this._catalog);

  static const pageSize = 20;

  final CatalogRepository _catalog;
  final Set<String> _saved = {};
  Timer? _searchDebounce;
  int _requestId = 0;
  List<Product> _products = const [];
  List<ProductCategory> _categories = const [];
  ExploreFilter _filter = ExploreFilter.all;
  bool _sortByPrice = false;
  bool _isLoading = false;
  bool _isLoadingCategories = false;
  bool _isLoadingStudios = false;
  String? _error;
  String? _categoriesError;
  String? _studiosError;
  String? _selectedCategoryId;
  int _page = 1;
  int _totalPages = 1;
  int _totalProducts = 0;
  String _rawQuery = '';
  List<Studio> _studios = const [];

  ExploreFilter get filter => _filter;
  bool get sortByPrice => _sortByPrice;
  bool get isLoading => _isLoading;
  bool get isLoadingCategories => _isLoadingCategories;
  bool get isLoadingStudios => _isLoadingStudios;
  String? get error => _error;
  String? get categoriesError => _categoriesError;
  String? get studiosError => _studiosError;
  String? get selectedCategoryId => _selectedCategoryId;
  List<ProductCategory> get categories => _categories;
  int get page => _page;
  int get totalPages => _totalPages;
  int get totalProducts => _totalProducts;
  String get rawQuery => _rawQuery;

  String get _query => _rawQuery.trim();

  List<Product> get visibleProducts {
    final result = List<Product>.of(_products);
    if (_sortByPrice) result.sort((a, b) => a.price.compareTo(b.price));
    return result;
  }

  List<Studio> get visibleStudios => _studios.where((studio) {
        return _query.isEmpty ||
            '${studio.displayName} ${studio.description}'
                .toLowerCase()
                .contains(_query.toLowerCase());
      }).toList(growable: false);

  bool get showProducts => _filter != ExploreFilter.studios;
  bool get showStudios => _filter != ExploreFilter.products;

  bool get noResults =>
      !_isLoading &&
      !_isLoadingStudios &&
      _error == null &&
      _studiosError == null &&
      switch (_filter) {
        ExploreFilter.all => _products.isEmpty && visibleStudios.isEmpty,
        ExploreFilter.products => _products.isEmpty,
        ExploreFilter.studios => visibleStudios.isEmpty,
      };

  Future<void> loadInitial() async {
    await loadProducts();
    await Future.wait([loadCategories(), loadStudios()]);
  }

  Future<void> refresh() => loadInitial();

  Future<void> loadProducts({int? requestedPage}) async {
    _searchDebounce?.cancel();
    final pageToLoad =
        (requestedPage ?? _page).clamp(1, math.max(1, _totalPages)).toInt();
    final requestId = ++_requestId;
    _page = pageToLoad;
    _products = const [];
    _error = null;
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _catalog.fetchProducts(
        page: pageToLoad,
        limit: pageSize,
        search: _query.isEmpty ? null : _query,
        categoryId: _selectedCategoryId,
      );
      if (requestId != _requestId) return;

      _products = result.products;
      _page = result.page;
      _totalPages = math.max(1, result.totalPages);
      _totalProducts = result.total;
    } on ApiException catch (error) {
      if (requestId == _requestId) _error = error.message;
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadCategories() async {
    _isLoadingCategories = true;
    _categoriesError = null;
    notifyListeners();
    try {
      _categories = await _catalog.fetchCategories();
    } on ApiException catch (error) {
      _categoriesError = error.message;
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  Future<void> loadStudios() async {
    _isLoadingStudios = true;
    _studiosError = null;
    notifyListeners();
    try {
      _studios = await _catalog.fetchShops();
    } on ApiException catch (error) {
      _studiosError = error.message;
    } finally {
      _isLoadingStudios = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    _requestId++;
    _rawQuery = value;
    _page = 1;
    _products = const [];
    _error = null;
    _isLoading = true;
    _searchDebounce?.cancel();
    notifyListeners();
    _searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () => loadProducts(requestedPage: 1),
    );
  }

  void setFilter(ExploreFilter value) {
    _filter = value;
    notifyListeners();
  }

  void setSortByPrice(bool value) {
    _sortByPrice = value;
    notifyListeners();
  }

  Future<void> setCategory(String? categoryId) async {
    if (_selectedCategoryId == categoryId) return;
    _selectedCategoryId = categoryId;
    await loadProducts(requestedPage: 1);
  }

  Future<void> goToPage(int requestedPage) async {
    await loadProducts(requestedPage: requestedPage);
  }

  bool isSaved(Product product) => _saved.contains(product.id ?? product.name);

  void toggleSaved(Product product) {
    final key = product.id ?? product.name;
    if (!_saved.add(key)) _saved.remove(key);
    notifyListeners();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _requestId++;
    super.dispose();
  }
}
