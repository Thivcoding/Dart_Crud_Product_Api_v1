class CreateProductRequest {
  final String name;
  final String description;
  final double price;
  final int stock;
  final String image;
  final String category;

  CreateProductRequest({
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.image,
    required this.category,
  });

  factory CreateProductRequest.fromJson(Map<String, dynamic> json) {
    return CreateProductRequest(
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      stock: json['stock'],
      image: json['image'],
      category: json['category'],
    );
  }
}