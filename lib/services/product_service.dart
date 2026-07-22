import 'package:product_api_dart/dto/create_product_request.dart';
import 'package:product_api_dart/dto/product_response.dart';
import 'package:product_api_dart/dto/update_product_request.dart';
import 'package:product_api_dart/models/product.dart';
import 'package:product_api_dart/repositories/product_repository.dart';
import 'package:product_api_dart/utils/file_handler.dart';
import 'package:product_api_dart/utils/validation.dart';

class ProductService {
  final ProductRepository productRepository =
      ProductRepository();

  // =====================================================
  // GET ALL PRODUCTS
  // =====================================================

  Future<List<ProductResponse>> getAllProducts() async {
    final products =
        await productRepository.getAllProducts();

    return products
        .map(
          (product) =>
              ProductResponse.fromModel(product),
        )
        .toList();
  }

  // =====================================================
  // GET PRODUCT BY ID
  // =====================================================

  Future<ProductResponse> getProductById(
    int id,
  ) async {
    final product =
        await productRepository.getProductById(id);

    if (product == null) {
      throw Exception('Product not found');
    }

    return ProductResponse.fromModel(product);
  }

  // =====================================================
  // CREATE PRODUCT
  // =====================================================

  Future<ProductResponse> createProduct(
    CreateProductRequest request, {
    String? imageFileName,
  }) async {
    // =====================================================
    // 1. VALIDATION
    // =====================================================

    final nameError = Validation.required(
      request.name,
      'Product name',
    );

    if (nameError != null) {
      throw Exception(nameError);
    }

    final descriptionError = Validation.required(
      request.description,
      'Product description',
    );

    if (descriptionError != null) {
      throw Exception(descriptionError);
    }

    final categoryError = Validation.required(
      request.category,
      'Product category',
    );

    if (categoryError != null) {
      throw Exception(categoryError);
    }

    final priceError = Validation.price(
      request.price,
    );

    if (priceError != null) {
      throw Exception(priceError);
    }

    final stockError = Validation.stock(
      request.stock,
    );

    if (stockError != null) {
      throw Exception(stockError);
    }

    // =====================================================
    // 2. DTO -> PRODUCT MODEL
    // =====================================================

    final product = Product(
      name: request.name.trim(),
      description: request.description.trim(),
      price: request.price,
      stock: request.stock,
      image: imageFileName,
      category: request.category.trim(),
    );

    // =====================================================
    // 3. CREATE PRODUCT
    // =====================================================

    try {
      final createdProduct =
          await productRepository.createProduct(
        product,
      );

      // ===================================================
      // 4. MODEL -> RESPONSE DTO
      // ===================================================

      return ProductResponse.fromModel(
        createdProduct,
      );
    } catch (e) {
      // ===================================================
      // ROLLBACK IMAGE IF DATABASE INSERT FAILED
      // ===================================================

      if (imageFileName != null) {
        await FileHandler.deleteImage(
          imageFileName,
        );
      }

      rethrow;
    }
  }

  // =====================================================
  // UPDATE PRODUCT
  // =====================================================

  Future<ProductResponse> updateProduct(
    UpdateProductRequest request,
    int id, {
    String? newImageFileName,
  }) async {
    // =====================================================
    // 1. CHECK PRODUCT EXISTS
    // =====================================================

    final existingProduct =
        await productRepository.getProductById(id);

    if (existingProduct == null) {
      throw Exception('Product not found');
    }

    // =====================================================
    // 2. VALIDATION
    // =====================================================

    final nameError = Validation.required(
      request.name,
      'Product name',
    );

    if (nameError != null) {
      throw Exception(nameError);
    }

    final descriptionError = Validation.required(
      request.description,
      'Product description',
    );

    if (descriptionError != null) {
      throw Exception(descriptionError);
    }

    final categoryError = Validation.required(
      request.category,
      'Product category',
    );

    if (categoryError != null) {
      throw Exception(categoryError);
    }

    final priceError = Validation.price(
      request.price,
    );

    if (priceError != null) {
      throw Exception(priceError);
    }

    final stockError = Validation.stock(
      request.stock,
    );

    if (stockError != null) {
      throw Exception(stockError);
    }

    // =====================================================
    // 3. IMAGE LOGIC
    // =====================================================

    // If user uploads new image
    // use new image
    //
    // If user does not upload image
    // keep old image

    final imageFileName =
        newImageFileName ??
        existingProduct.image;

    // =====================================================
    // 4. DTO -> UPDATED PRODUCT MODEL
    // =====================================================

    final updatedProduct = Product(
      id: existingProduct.id,
      name: request.name.trim(),
      description: request.description.trim(),
      price: request.price,
      stock: request.stock,
      image: imageFileName,
      category: request.category.trim(),
      createdAt: existingProduct.createdAt,
      updatedAt: DateTime.now(),
    );

    try {
      // ===================================================
      // 5. UPDATE DATABASE
      // ===================================================

      final product =
          await productRepository.updateProduct(
        updatedProduct,
      );

      // ===================================================
      // 6. DELETE OLD IMAGE
      // Only if new image uploaded
      // ===================================================

      if (newImageFileName != null &&
          existingProduct.image != null &&
          existingProduct.image !=
              newImageFileName) {
        await FileHandler.deleteImage(
          existingProduct.image,
        );
      }

      // ===================================================
      // 7. MODEL -> RESPONSE DTO
      // ===================================================

      return ProductResponse.fromModel(
        product,
      );
    } catch (e) {
      // ===================================================
      // ROLLBACK NEW IMAGE
      // ===================================================

      if (newImageFileName != null) {
        await FileHandler.deleteImage(
          newImageFileName,
        );
      }

      rethrow;
    }
  }

  // =====================================================
  // DELETE PRODUCT
  // =====================================================

  Future<void> deleteProduct(
    int id,
  ) async {
    // =====================================================
    // 1. CHECK PRODUCT EXISTS
    // =====================================================

    final product =
        await productRepository.getProductById(id);

    if (product == null) {
      throw Exception('Product not found');
    }

    // =====================================================
    // 2. DELETE DATABASE RECORD
    // =====================================================

    await productRepository.deleteProduct(id);

    // =====================================================
    // 3. DELETE IMAGE FILE
    // =====================================================

    if (product.image != null) {
      await FileHandler.deleteImage(
        product.image,
      );
    }
  }
}