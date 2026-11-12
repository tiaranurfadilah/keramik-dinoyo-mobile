import '../dummy_data.dart';
import '../models/studio.dart';

// Sumber data katalog: karya dan studio. Sekarang memakai data contoh.
// Untuk memakai server, ganti isi getter di bawah dengan panggilan API.
class CatalogRepository {
  CatalogRepository._();
  static final CatalogRepository instance = CatalogRepository._();

  List<Product> get allProducts => products;

  List<Studio> get studios => _studios;

  List<Product> productsOf(String studioName) =>
      products.where((p) => p.shopName == studioName).toList();

  Studio studioOf(String name) {
    for (final s in _studios) {
      if (s.name == name) return s;
    }
    return Studio.basic(name);
  }

  // Isi phone dengan nomor WhatsApp pengrajin (format internasional tanpa plus,
  // misalnya '6281234567890'). Selama kosong, tombol kontak dinonaktifkan.
  static const List<Studio> _studios = [
    Studio(
      name: 'Studio Pak Slamet',
      displayName: 'Studio Pak Slamet Riyadi',
      label: 'Maestro Dinoyo',
      description: 'Pengrajin gerabah dan stoneware bakaran tinggi.',
      about:
          'Studio Pak Slamet Riyadi adalah pengrajin lokal Dinoyo yang menghasilkan karya keramik handmade. Studio ini melestarikan teknik putar tradisional dengan tanah liat lokal dan pembakaran tungku.',
      badge: 'Bengkel aktif',
      rating: 4.9,
      kind: StudioKind.workshop,
      chips: ['Generasi ke-2', 'Est. 1984'],
      features: ['Tungku kayu 1200\u00B0C', 'Kaolin alami Dinoyo'],
      workshopId: 'ws-1',
      phone: null,
    ),
    Studio(
      name: 'Toko Keramik Bu Sari',
      displayName: 'Toko Keramik Bu Sari',
      label: 'Pengrajin Dinoyo',
      description: 'Keramik dekoratif buatan tangan khas Dinoyo.',
      about:
          'Toko Keramik Bu Sari adalah toko keramik di sentra Dinoyo. Jelajahi koleksi karya yang tersedia dan hubungi pengrajin untuk menanyakan informasi lebih lanjut.',
      badge: 'Toko pilihan',
      rating: 4.8,
      kind: StudioKind.store,
      chips: ['Koleksi Lokal', 'Sentra Dinoyo'],
      phone: null,
    ),
  ];
}
