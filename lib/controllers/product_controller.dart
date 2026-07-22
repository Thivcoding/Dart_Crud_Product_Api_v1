import 'dart:convert';

import 'package:product_api_dart/dto/create_product_request.dart';
import 'package:product_api_dart/dto/update_product_request.dart';
import 'package:product_api_dart/services/product_service.dart';
import 'package:product_api_dart/utils/response.dart';
import 'package:shelf/shelf.dart';

class ProductController {
  final ProductService productService = ProductService();

  // =====================================================
  // GET ALL PRODUCTS
  // =====================================================

  Future<Response> getAllProducts(Request request) async {
    try {
      final products = await productService.getAllProducts();

      return ApiResponse.success(
        statusCode: 200,
        message: 'Products retrieved successfully',
        data: products.map((product) => product.toJson()).toList(),
      );
    } catch (e) {
      return ApiResponse.error(
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  // =====================================================
  // GET PRODUCT BY ID
  // =====================================================

  Future<Response> getProductById(
    Request request,
    String id,
  ) async {
    try {
      // Convert ID String -> int
      final productId = int.parse(id);

      // Get product
      final product =
          await productService.getProductById(productId);

      return ApiResponse.success(
        statusCode: 200,
        message: 'Product retrieved successfully',
        data: product.toJson(),
      );
    } catch (e) {
      return ApiResponse.error(
        statusCode: 404,
        message: e.toString(),
      );
    }
  }

  // =====================================================
  // CREATE PRODUCT
  // =====================================================

  Future<Response> createProduct(Request request) async {
    try {
      // 1. Read request body
      final body = await request.readAsString();

      // 2. JSON String -> Map
      final jsonData = jsonDecode(body);

      // 3. Map -> CreateProductRequest
      final createProductRequest =
          CreateProductRequest.fromJson(jsonData);

      // 4. Call Service
      final product = await productService.createProduct(
        createProductRequest,
      );

      // 5. Return created product
      return ApiResponse.success(
        statusCode: 201,
        message: 'Product created successfully',
        data: product.toJson(),
      );
    } catch (e) {
      return ApiResponse.error(
        statusCode: 400,
        message: e.toString(),
      );
    }
  }

  // =====================================================
  // UPDATE PRODUCT
  // =====================================================

  Future<Response> updateProduct(
    Request request,
    String id,
  ) async {
    try {
      // 1. Convert ID String -> int
      final productId = int.parse(id);

      // 2. Read request body
      final body = await request.readAsString();

      // 3. JSON String -> Map
      final jsonData = jsonDecode(body);

      // 4. Map -> UpdateProductRequest
      final updateProductRequest =
          UpdateProductRequest.fromJson(jsonData);

      // 5. Call Service
      final product = await productService.updateProduct(
        updateProductRequest,
        productId,
      );

      // 6. Return updated product
      return ApiResponse.success(
        statusCode: 200,
        message: 'Product updated successfully',
        data: product.toJson(),
      );
    } catch (e) {
      return ApiResponse.error(
        statusCode: 400,
        message: e.toString(),
      );
    }
  }

  // =====================================================
  // DELETE PRODUCT
  // =====================================================

  Future<Response> deleteProduct(
    Request request,
    String id,
  ) async {
    try {
      // Convert ID String -> int
      final productId = int.parse(id);

      // Delete product
      await productService.deleteProduct(productId);

      return ApiResponse.success(
        statusCode: 200,
        message: 'Product deleted successfully',
      );
    } catch (e) {
      return ApiResponse.error(
        statusCode: 404,
        message: e.toString(),
      );
    }
  }
}