import 'package:keramik_dinoyo_mobile/config/api_config.dart';

enum StudioKind { workshop, store }

class Studio {
  final String name; // sama dengan Product.shopName
  final String? id;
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
  final String image;
  final String? address;

  const Studio({
    required this.name,
    this.id,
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
    this.image = '',
    this.address,
  });

  factory Studio.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id == null || name is! String || name.trim().isEmpty) {
      throw const FormatException('Format toko dari backend tidak valid.');
    }

    final description = _optionalString(json['description']) ??
        'Toko keramik di sentra Dinoyo.';
    final image = _optionalString(json['image_url']) ??
        _optionalString(json['image']);
    return Studio(
      id: id.toString(),
      name: name,
      displayName: name,
      label: 'Pengrajin Dinoyo',
      description: description,
      about: description,
      badge: json['is_active'] == false ? 'Tidak aktif' : 'Toko lokal',
      rating: 0,
      kind: StudioKind.store,
      chips: const ['Koleksi Lokal', 'Sentra Dinoyo'],
      phone: _optionalString(json['whatsapp']),
      address: _optionalString(json['address']),
      image: image == null ? '' : ApiConfig.resolveImageUrl(image),
    );
  }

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

String? _optionalString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
