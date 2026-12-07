
import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';

class WorkshopRepository extends ChangeNotifier {
  WorkshopRepository._({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  static final WorkshopRepository instance = WorkshopRepository._();

  final ApiClient _apiClient;

  List<Workshop> _workshops = const [];
  final List<Registration> _registrations = [];
  final List<Review> _reviews = [];

  String? error;
  bool isLoading = false;
  bool isLoadingReviews = false;

  List<Workshop> get workshops => List.unmodifiable(_workshops);
  List<Registration> get registrations => List.unmodifiable(_registrations);
  List<Review> get reviews => List.unmodifiable(_reviews);

  Tour get tour => const Tour(
        category: 'JELAJAH KAMPUNG',
        title: 'Jelajah Kampung Dinoyo',
        summary:
            'Susuri kampung keramik dan lihat rute kunjungan lewat Google Maps.',
        duration: '',
        priceLabel: '',
        rating: 0,
        reviewCount: 0,
        image: 'assets/images/home.png',
        tags: [],
      );

  Future<void> fetchWorkshops() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await _apiClient.get('/workshops');

      if (response is! Map<String, dynamic> ||
          response['success'] != true ||
          response['data'] is! List) {
        throw const ApiException(
          'Format daftar lokakarya dari backend tidak valid.',
        );
      }

      _workshops = (response['data'] as List).map((item) {
        if (item is! Map<String, dynamic>) {
          throw const ApiException(
            'Format salah satu lokakarya tidak valid.',
          );
        }

        try {
          return Workshop.fromJson(item);
        } on FormatException catch (e) {
          throw ApiException(e.message);
        }
      }).toList(growable: false);
    } on ApiException catch (e) {
      error = e.message;
      _workshops = const [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerWorkshop(Registration registration) async {
    throw const ApiException(
      'Pendaftaran lokakarya belum didukung layanan backend. Silakan hubungi pengrajin untuk bantuan.',
    );
  }

  // Mengambil semua ulasan publik dari seluruh pengunjung.
  Future<void> fetchPublicReviews() async {
    isLoadingReviews = true;
    notifyListeners();

    try {
      final response = await _apiClient.get('/reviews');

      if (response is! Map<String, dynamic> ||
          response['success'] != true ||
          response['data'] is! List) {
        throw const ApiException(
          'Data ulasan publik tidak valid.',
        );
      }

      final loadedReviews = (response['data'] as List).map((item) {
        if (item is! Map<String, dynamic>) {
          throw const ApiException(
            'Format salah satu ulasan tidak valid.',
          );
        }

        return Review.fromJson(item);
      }).toList(growable: false);

      _reviews
        ..clear()
        ..addAll(loadedReviews);
    } finally {
      isLoadingReviews = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyReviews() async {
    isLoadingReviews = true;
    notifyListeners();

    try {
      final response = await _apiClient.get('/reviews/mine');

      if (response is! Map<String, dynamic> ||
          response['success'] != true ||
          response['data'] is! List) {
        throw const ApiException(
          'Data daftar ulasan tidak valid.',
        );
      }

      final loadedReviews = (response['data'] as List).map((item) {
        if (item is! Map<String, dynamic>) {
          throw const ApiException(
            'Format salah satu ulasan tidak valid.',
          );
        }

        return Review.fromJson(item);
      }).toList(growable: false);

      _reviews
        ..clear()
        ..addAll(loadedReviews);
    } finally {
      isLoadingReviews = false;
      notifyListeners();
    }
  }

  Future<void> submitReview(Review review) async {
    final response = await _apiClient.post(
      '/reviews',
      body: {
        'rating': review.rating,
        'comment': review.text.trim(),
        'tags': review.tags,
      },
    );

    if (response is! Map<String, dynamic> ||
        response['success'] != true ||
        response['data'] is! Map<String, dynamic>) {
      throw const ApiException(
        'Format respons penyimpanan ulasan tidak valid.',
      );
    }

    final savedReview = Review.fromJson(
      response['data'] as Map<String, dynamic>,
    );

    _reviews.removeWhere(
      (item) => item.id != null && item.id == savedReview.id,
    );
    _reviews.insert(0, savedReview);

    notifyListeners();
  }
}
