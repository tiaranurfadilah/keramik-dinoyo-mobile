import 'package:flutter/foundation.dart';

import '../models/workshop.dart';

// Sekarang data disimpan di memori aplikasi.
// Untuk memakai server, ganti isi fungsi di bawah dengan panggilan API
// dan layar tidak perlu diubah.
class WorkshopRepository extends ChangeNotifier {
  WorkshopRepository._();
  static final WorkshopRepository instance = WorkshopRepository._();

  final List<Registration> _registrations = [];
  final List<Review> _reviews = [];

  List<Workshop> get workshops => _workshops;
  Tour get tour => _tour;
  List<Registration> get registrations => List.unmodifiable(_registrations);
  List<Review> get reviews => List.unmodifiable(_reviews.reversed);

  Future<void> registerWorkshop(Registration registration) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _registrations.add(registration);
    notifyListeners();
  }

  Future<void> submitReview(Review review) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _reviews.add(review);
    notifyListeners();
  }

  static const List<Workshop> _workshops = [
    Workshop(
      id: 'ws-1',
      category: 'WORKSHOP KERAMIK',
      title: 'Buat Keramikmu Sendiri',
      summary: 'Belajar membentuk keramik bersama pengrajin lokal dari meja putar hingga siap bakar.',
      headline: 'Rasakan pengalaman membuat keramik langsung bersama pengrajin Dinoyo.',
      about: 'Tenggelamkan kedua tanganmu dalam sejuknya tanah liat kaolin alami. Di studio komunal yang tenang dan asri, kamu akan dipandu langkah demi langkah: merasakan ritme meja putar, membentuk lekuk mangkuk atau vas idaman, hingga memberi sentuhan personal sebelum masuk ke pembakaran.',
      studio: 'Studio Pak Slamet - Sentra Keramik Dinoyo',
      address: 'Jl. MT Haryono Gg. IX No. 14, Dinoyo, Kec. Lowokwaru, Kota Malang',
      area: 'Sentra Kriya Keramik Dinoyo, Malang',
      mapNote: '5 menit dari Suhat Malang',
      duration: '\u00B12 jam',
      price: 75000,
      capacity: 6,
      rating: 4.9,
      reviewCount: 120,
      image: 'assets/images/home.png',
      mapImage: 'assets/images/map.png',
      slotNote: 'Sisa 3 slot besok',
      tags: ['Sudah termasuk tanah liat', 'Didampingi maestro', 'Hasil karya dibawa pulang'],
      benefits: [
        Benefit('Mengenal Tanah Liat', 'Memahami tekstur dan karakter tanah liat kaolin khas Dinoyo yang kenyal dan lentur.'),
        Benefit('Membentuk Keramik Mandiri', 'Praktik langsung 1-on-1 di meja putar pottery wheel dengan porsi tanah liat 1kg.'),
        Benefit('Teknik Dasar Kriya', 'Dipandu teknik centering, pulling, open-up hingga tahap finishing bibir keramik.'),
        Benefit('Bawa Pulang Karyamu', '1 hasil karya keramik siap bawa pulang setelah proses pengeringan studio.'),
      ],
      instructor: 'Pak Slamet Riyadi',
      instructorRole: 'Master Kriya',
      instructorBio: 'Generasi ke-2 Pengrajin Keramik Dinoyo (30+ th)',
      sessions: [
        WorkshopSession('Sesi Pagi', '09.30 WIB', 'Tersisa 3 meja'),
        WorkshopSession('Sesi Sore', '14.00 WIB', 'Tersisa 5 meja'),
      ],
    ),
  ];

  static const Tour _tour = Tour(
    category: 'JELAJAH KAMPUNG',
    title: 'Jelajah Kampung Dinoyo',
    summary: 'Kenali lebih dekat denyut kehidupan, tungku pembakaran kuno, dan cerita Kampung Keramik Dinoyo.',
    duration: '\u00B11.5 jam',
    priceLabel: 'Gratis / Donasi',
    rating: 4.8,
    reviewCount: 85,
    image: 'assets/images/home2.png',
    tags: ['Kunjungi 5+ studio tertua', 'Cerita sejarah 1957', 'Spot foto tembikar'],
  );
}
