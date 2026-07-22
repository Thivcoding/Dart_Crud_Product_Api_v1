import 'package:product_api_dart/dto/create_product_request.dart';
import 'package:product_api_dart/dto/update_product_request.dart';
import 'package:product_api_dart/services/product_service.dart';
import 'package:product_api_dart/utils/file_handler.dart';
import 'package:product_api_dart/utils/multipart_helper.dart';
import 'package:product_api_dart/utils/response.dart';
import 'package:shelf/shelf.dart';

class ProductController {
  final ProductService productService =
      ProductService();

  // =====================================================
  // GET ALL PRODUCTS
  // =====================================================

  Future<Response> getAllProducts(
    Request request,
  ) async {
    try {
      final products =
          await productService.getAllProducts();

      return ApiResponse.success(
        statusCode: 200,
        message:
            'Products retrieved successfully',
        data: products
            .map(
              (product) =>
                  product.toJson(),
            )
            .toList(),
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
      final productId =
          int.parse(id);

      final product =
          await productService
              .getProductById(
        productId,
      );

      return ApiResponse.success(
        statusCode: 200,
        message:
            'Product retrieved successfully',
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

  Future<Response> createProduct(
    Request request,
  ) async {
    String? savedImageFileName;

    try {
      // =================================================
      // 1. PARSE MULTIPART
      // =================================================

      final multipart =
          await MultipartHelper.parse(
        request,
      );

      final fields =
          multipart.fields;

      // =================================================
      // DEBUG
      // =================================================

      print(
        'FIELDS: $fields',
      );

      print(
        'FILES COUNT: '
        '${multipart.files.length}',
      );

      // =================================================
      // 2. FIND IMAGE
      // =================================================

      MultipartFileData? imageFile;

      for (final file
          in multipart.files) {
        print(
          'FILE FIELD: '
          '${file.fieldName}',
        );

        print(
          'FILE NAME: '
          '${file.fileName}',
        );

        print(
          'FILE TYPE: '
          '${file.contentType}',
        );

        print(
          'FILE SIZE: '
          '${file.bytes.length}',
        );

        if (file.fieldName == 'image') {
          imageFile = file;
        }
      }

      // =================================================
      // 3. VALIDATE IMAGE
      // =================================================

      if (imageFile == null) {
        throw Exception(
          'Image file is required',
        );
      }

      // =================================================
      // 4. SAVE IMAGE
      // =================================================

      savedImageFileName =
          await FileHandler.saveImage(
        bytes:
            imageFile.bytes,
        originalName:
            imageFile.fileName,
      );

      print(
        '✅ Image saved: '
        '$savedImageFileName',
      );

      // =================================================
      // 5. CREATE DTO
      // =================================================

      final createRequest =
          CreateProductRequest(
        name:
            fields['name'] ?? '',
        description:
            fields['description'] ?? '',
        price:
            double.parse(
          fields['price'] ?? '0',
        ),
        stock:
            int.parse(
          fields['stock'] ?? '0',
        ),
        category:
            fields['category'] ?? '',
      );

      // =================================================
      // 6. CALL SERVICE
      // =================================================

      final product =
          await productService.createProduct(
        createRequest,
        imageFileName:
            savedImageFileName,
      );

      // =================================================
      // 7. RESPONSE
      // =================================================

      return ApiResponse.success(
        statusCode: 201,
        message:
            'Product created successfully',
        data:
            product.toJson(),
      );
    } catch (e) {
      // =================================================
      // ROLLBACK IMAGE
      // =================================================

      if (savedImageFileName != null) {
        await FileHandler.deleteImage(
          savedImageFileName,
        );
      }

      print(
        '❌ Create product error: $e',
      );

      return ApiResponse.error(
        statusCode: 400,
        message:
            e.toString(),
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
    String? newImageFileName;

    try {
      // =================================================
      // 1. PARSE ID
      // =================================================

      final productId =
          int.parse(id);

      // =================================================
      // 2. PARSE MULTIPART
      // =================================================

      final multipart =
          await MultipartHelper.parse(
        request,
      );

      final fields =
          multipart.fields;

      // =================================================
      // 3. GET NEW IMAGE
      // =================================================

      final imageFile =
          multipart.files
              .where(
                (file) =>
                    file.fieldName ==
                    'image',
              )
              .firstOrNull;

      // =================================================
      // 4. SAVE NEW IMAGE
      // =================================================

      if (imageFile != null) {
        newImageFileName =
            await FileHandler.saveImage(
          bytes:
              imageFile.bytes,
          originalName:
              imageFile.fileName,
        );
      }

      // =================================================
      // 5. CREATE UPDATE DTO
      // =================================================

      final updateRequest =
          UpdateProductRequest(
        name:
            fields['name'] ?? '',
        description:
            fields['description'] ?? '',
        price:
            double.parse(
          fields['price'] ?? '0',
        ),
        stock:
            int.parse(
          fields['stock'] ?? '0',
        ),
        category:
            fields['category'] ?? '',
      );

      // =================================================
      // 6. CALL SERVICE
      // =================================================

      final product =
          await productService.updateProduct(
        updateRequest,
        productId,
        newImageFileName:
            newImageFileName,
      );

      // =================================================
      // 7. RESPONSE
      // =================================================

      return ApiResponse.success(
        statusCode: 200,
        message:
            'Product updated successfully',
        data:
            product.toJson(),
      );
    } catch (e) {
      // Delete new image if update failed
      if (newImageFileName != null) {
        await FileHandler.deleteImage(
          newImageFileName,
        );
      }

      return ApiResponse.error(
        statusCode: 400,
        message:
            e.toString(),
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
      final productId =
          int.parse(id);

      await productService
          .deleteProduct(
        productId,
      );

      return ApiResponse.success(
        statusCode: 200,
        message:
            'Product deleted successfully',
      );
    } catch (e) {
      return ApiResponse.error(
        statusCode: 404,
        message:
            e.toString(),
      );
    }
  }
}