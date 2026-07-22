import 'package:product_api_dart/models/product.dart';

class ProductResponse {
  final int? id;
  final String? name;
  final String? description;
  final double? price;
  final int? stock;
  final String? image;
  final String? category;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProductResponse({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.image,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  // =====================================================
  // FROM MODEL
  // =====================================================

  factory ProductResponse.fromModel(
    Product product,
  ) {
    return ProductResponse(
      id: product.id,
      name: product.name,
      description: product.description,
      price: product.price,
      stock: product.stock,
      image: product.image,
      category: product.category,
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    );
  }

  // =====================================================
  // TO JSON
  // =====================================================

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'image': image,
      'category': category,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}