enum StudioKind { workshop, store }

class Studio {
  final String name; // sama dengan Product.shopName
  final String displayName;
  final String label;
  final String description;
  final String about;
  final String badge;
  final double rating;
  final StudioKind kind;
  final List<String> chips;
  final List<String> features;
  final String? workshopId;
  final String? phone; // format internasional tanpa plus, mis. 6281234567890

  const Studio({
    required this.name,
    required this.displayName,
    required this.label,
    required this.description,
    required this.about,
    required this.badge,
    required this.rating,
    required this.kind,
    required this.chips,
    this.features = const [],
    this.workshopId,
    this.phone,
  });

  /// Studio cadangan untuk nama toko yang belum punya data sendiri.
  factory Studio.basic(String name) {
    return Studio(
      name: name,
      displayName: name,
      label: 'Pengrajin Dinoyo',
      description: 'Toko keramik di sentra Dinoyo.',
      about:
          '$name adalah toko keramik di sentra Dinoyo. Jelajahi koleksi karya yang tersedia dan hubungi pengrajin untuk menanyakan informasi lebih lanjut.',
      badge: 'Toko lokal',
      rating: 0,
      kind: StudioKind.store,
      chips: const ['Koleksi Lokal', 'Sentra Dinoyo'],
    );
  }
}
