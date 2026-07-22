class CreateProductRequest {
    final String name;
    final String description;
    final double price;
    final int stock;
    final String category;

    CreateProductRequest({
      required this.name,
      required this.description,
      required this.price,
      required this.stock,
      required this.category,
    });

    factory CreateProductRequest.fromJson(
      Map<String, dynamic> json,
    ) {
      return CreateProductRequest(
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