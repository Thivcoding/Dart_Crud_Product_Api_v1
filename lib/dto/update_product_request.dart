class UpdateProductRequest {
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;

  UpdateProductRequest({
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
  });

  factory UpdateProductRequest.fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateProductRequest(
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      stock: json['stock'] as int,
      category: json['category'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category': category,
    };
  }
}