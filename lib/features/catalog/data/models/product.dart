import 'package:keramik_dinoyo_mobile/config/api_config.dart';

class Product {
  final String? id;
  final String name;
  final String category;
  final String? categoryId;
  final String image;
  final int price;
  final int stock;
  final String shopName;
  final double rating;
  final int ratingCount;
  final String description;
  final String material;
  final String capacity;
  final String finishing;
  final String character;
  final bool limitedBatch;

  const Product({
    this.id,
    required this.name,
    required this.category,
    this.categoryId,
    required this.image,
    required this.price,
    this.stock = 0,
    required this.shopName,
    this.rating = 0,
    this.ratingCount = 0,
    required this.description,
    required this.material,
    required this.capacity,
    required this.finishing,
    required this.character,
    this.limitedBatch = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    final shop = json['shop'];
    final image = json['image_url'] ?? json['image'];

    return Product(
      id: json['id']?.toString(),
      name: _requiredString(json['name'], 'name'),
      category: category is Map<String, dynamic>
          ? _optionalString(category['name']) ?? 'Tanpa kategori'
          : 'Tanpa kategori',
      categoryId: json['category_id']?.toString(),
      image: image is String && image.isNotEmpty
          ? ApiConfig.resolveImageUrl(image)
          : '',
      price: _integer(json['price'], 'price'),
      stock: _integer(json['stock'], 'stock'),
      shopName: shop is Map<String, dynamic>
          ? _optionalString(shop['name']) ?? 'Pengrajin Dinoyo'
          : 'Pengrajin Dinoyo',
      rating: (_number(json['rating']) ?? 0).toDouble(),
      ratingCount: _integerOrDefault(json['rating_count'], 0),
      description: _optionalString(json['description']) ?? '',
      material: _optionalString(json['material']) ?? 'Belum tersedia',
      capacity: _optionalString(json['capacity']) ?? 'Belum tersedia',
      finishing: _optionalString(json['finishing']) ?? 'Belum tersedia',
      character: _optionalString(json['character']) ?? 'Belum tersedia',
      limitedBatch: json['limited_batch'] == true,
    );
  }
}

String _requiredString(Object? value, String field) {
  if (value is String && value.trim().isNotEmpty) return value;
  throw FormatException('Field produk "$field" tidak valid.');
}

String? _optionalString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

int _integer(Object? value, String field) {
  final number = _number(value);
  if (number == null) {
    throw FormatException('Field produk "$field" tidak valid.');
  }
  return number.round();
}

int _integerOrDefault(Object? value, int fallback) =>
    _number(value)?.round() ?? fallback;

num? _number(Object? value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value);
  return null;
}
