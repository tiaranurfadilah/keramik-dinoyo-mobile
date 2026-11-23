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

  List<Workshop> get workshops => List.unmodifiable(_workshops);
  List<Registration> get registrations => List.unmodifiable(_registrations);
  List<Review> get reviews => List.unmodifiable(_reviews.reversed);

  // The backend has no tour endpoint, so keep the tour feature out of API data.
  Tour get tour => const Tour(
        category: 'JELAJAH KAMPUNG',
        title: 'Jelajah Kampung Dinoyo',
        summary: 'Informasi tur belum tersedia dari backend.',
        duration: 'Belum tersedia',
        priceLabel: 'Belum tersedia',
        rating: 0,
        reviewCount: 0,
        image: '',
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
        throw const ApiException('Format daftar workshop dari backend tidak valid.');
      }
      _workshops = (response['data'] as List).map((item) {
        if (item is! Map<String, dynamic>) {
          throw const ApiException('Format salah satu workshop tidak valid.');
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
      'Pendaftaran workshop belum didukung backend; endpoint booking belum tersedia.',
    );
  }

  Future<void> submitReview(Review review) async {
    throw const ApiException(
      'Ulasan dari layar ini belum didukung backend. Endpoint ulasan memerlukan product_id.',
    );
  }
}
