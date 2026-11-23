class ProductCategory {
  const ProductCategory({required this.id, required this.name});

  final String id;
  final String name;

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id == null || name is! String || name.trim().isEmpty) {
      throw const FormatException('Format kategori dari backend tidak valid.');
    }
    return ProductCategory(id: id.toString(), name: name);
  }
}
