
import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';

class ReviewViewModel extends ChangeNotifier {
  ReviewViewModel(this._repository);

  final WorkshopRepository _repository;

  static const int minChars = 10;

  bool _saving = false;
  bool _loading = false;
  String _error = '';

  bool get isSaving => _saving;
  bool get isLoading => _loading;
  String get error => _error;

  List<Review> get reviews => _repository.reviews;

  String? validate({required int rating, required String text}) {
    if (rating < 1) return 'Pilih jumlah bintang dulu.';

    if (text.trim().length < minChars) {
      return 'Ceritakan pengalamanmu minimal $minChars huruf.';
    }

    return null;
  }

  void clearError() {
    if (_error.isEmpty) return;

    _error = '';
    notifyListeners();
  }

  Future<void> fetchPublicReviews() async {
    if (_loading) return;

    _loading = true;
    _error = '';
    notifyListeners();

    try {
      await _repository.fetchPublicReviews();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> submit({
    required String target,
    required int rating,
    required List<String> tags,
    required String text,
  }) async {
    if (_saving) return false;

    final problem = validate(rating: rating, text: text);

    if (problem != null) {
      _error = problem;
      notifyListeners();
      return false;
    }

    _saving = true;
    _error = '';
    notifyListeners();

    try {
      await _repository.submitReview(
        Review(
          target: target,
          rating: rating,
          tags: tags,
          text: text.trim(),
          createdAt: DateTime.now(),
        ),
      );

      _saving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _saving = false;
      _error = 'Ulasan gagal dikirim: $e';
      notifyListeners();
      return false;
    }
  }
}
