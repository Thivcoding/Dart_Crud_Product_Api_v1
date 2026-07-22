class UpdateProductRequest {
  final String name;
  final String description;
  final double price;
  final int stock;
  final String image;
  final String category;

  UpdateProductRequest({
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.image,
    required this.category,
  });

  factory UpdateProductRequest.fromJson(Map<String, dynamic> json) {
    return UpdateProductRequest(
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      stock: json['stock'],
      image: json['image'],
      category: json['category'],
    );
  }
}