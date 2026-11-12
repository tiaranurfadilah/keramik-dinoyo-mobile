import 'package:flutter/foundation.dart';

import '../data/dummy_data.dart';
import '../data/models/studio.dart';
import '../data/repositories/catalog_repository.dart';

enum ExploreFilter { all, products, studios }

class ExploreViewModel extends ChangeNotifier {
  ExploreViewModel(this._catalog);

  final CatalogRepository _catalog;

  ExploreFilter _filter = ExploreFilter.all;
  bool _sortByPrice = false;
  String _rawQuery = '';
  final Set<String> _saved = {};

  ExploreFilter get filter => _filter;
  bool get sortByPrice => _sortByPrice;
  String get rawQuery => _rawQuery;

  String get _query => _rawQuery.trim().toLowerCase();

  List<Product> get visibleProducts {
    final result = _catalog.allProducts.where((p) {
      if (_query.isEmpty) return true;
      return '${p.name} ${p.category} ${p.shopName}'
          .toLowerCase()
          .contains(_query);
    }).toList();

    if (_sortByPrice) result.sort((a, b) => a.price.compareTo(b.price));

    return result;
  }

  List<Studio> get visibleStudios => _catalog.studios.where((s) {
        return _query.isEmpty ||
            '${s.displayName} ${s.description}'.toLowerCase().contains(_query);
      }).toList();

  bool get showProducts => _filter != ExploreFilter.studios;
  bool get showStudios => _filter != ExploreFilter.products;

  bool get noResults => switch (_filter) {
        ExploreFilter.all =>
          visibleProducts.isEmpty && visibleStudios.isEmpty,
        ExploreFilter.products => visibleProducts.isEmpty,
        ExploreFilter.studios => visibleStudios.isEmpty,
      };

  bool isSaved(Product p) => _saved.contains(p.name);

  void toggleSaved(Product p) {
    if (!_saved.add(p.name)) _saved.remove(p.name);
    notifyListeners();
  }

  void setFilter(ExploreFilter value) {
    _filter = value;
    notifyListeners();
  }

  void setSortByPrice(bool value) {
    _sortByPrice = value;
    notifyListeners();
  }

  void setQuery(String value) {
    _rawQuery = value;
    notifyListeners();
  }
}
