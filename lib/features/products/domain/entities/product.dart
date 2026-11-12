class Product {
  final String name;
  final String category;
  final String image;
  final int price;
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
    required this.name,
    required this.category,
    required this.image,
    required this.price,
    required this.shopName,
    required this.rating,
    required this.ratingCount,
    required this.description,
    required this.material,
    required this.capacity,
    required this.finishing,
    required this.character,
    this.limitedBatch = false,
  });
}
