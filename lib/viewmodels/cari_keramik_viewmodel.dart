import 'package:flutter/foundation.dart';

import '../data/dummy_data.dart';

// Pencarian karya berdasarkan kategori dan anggaran (berbasis filter).
class CariKeramikViewModel extends ChangeNotifier {
  static const List<String> budgetLabels = [
    'Semua anggaran',
    'Di bawah 100 rb',
    '100 rb - 250 rb',
    'Di atas 250 rb',
  ];

  String? _category;
  int _budget = 0;

  String? get category => _category;
  int get budget => _budget;

  List<String> get categories =>
      products.map((p) => p.category).toSet().toList();

  List<Product> get results => products
      .where(
        (p) =>
            (_category == null || p.category == _category) &&
            _fits(_priceOf(p)),
      )
      .toList();

  num _priceOf(Product p) => num.tryParse('${p.price}') ?? 0;

  bool _fits(num price) {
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

  void selectCategory(String? value) {
    _category = value;
    notifyListeners();
  }

  void selectBudget(int index) {
    _budget = index;
    notifyListeners();
  }
}
