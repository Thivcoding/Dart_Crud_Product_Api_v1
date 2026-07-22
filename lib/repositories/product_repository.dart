import 'package:postgres/postgres.dart';
import 'package:product_api_dart/database/database_connection.dart';
import '../models/product.dart';

class ProductRepository {
  // =====================================================
  // MAP DATABASE ROW -> PRODUCT
  // =====================================================

  Product mapProduct(ResultRow row) {
    return Product(
      id: row[0] as int,

      name: row[1] as String,

      description: row[2] as String?,

      price: double.parse(
        row[3].toString(),
      ),

      stock: row[4] as int,

      // Image file name
      image: row[5] as String?,

      category: row[6] as String?,

      createdAt: row[7] as DateTime,

      updatedAt: row[8] as DateTime,
    );
  }

  // =====================================================
  // GET ALL PRODUCTS
  // =====================================================

  Future<List<Product>> getAllProducts() async {
    try {
      final connection =
          Database.connection;

      final result =
          await connection.execute(
        Sql('''
          SELECT
            id,
            name,
            description,
            price,
            stock,
            image,
            category,
            created_at,
            updated_at
          FROM products
          ORDER BY id DESC
        '''),
      );

      return result
          .map(
            (row) => mapProduct(row),
          )
          .toList();
    } catch (e) {
      throw Exception(
        'Get all products error: $e',
      );
    }
  }

  // =====================================================
  // GET PRODUCT BY ID
  // =====================================================

  Future<Product?> getProductById(
    int id,
  ) async {
    try {
      final connection =
          Database.connection;

      final result =
          await connection.execute(
        Sql('''
          SELECT
            id,
            name,
            description,
            price,
            stock,
            image,
            category,
            created_at,
            updated_at
          FROM products
          WHERE id = \$1
        '''),
        parameters: [id],
      );

      if (result.isEmpty) {
        return null;
      }

      return mapProduct(
        result.first,
      );
    } catch (e) {
      throw Exception(
        'Get product error: $e',
      );
    }
  }

  // =====================================================
  // CREATE PRODUCT
  // =====================================================

  Future<Product> createProduct(
    Product product,
  ) async {
    try {
      final connection =
          Database.connection;

      final result =
          await connection.execute(
        Sql('''
          INSERT INTO products
          (
            name,
            description,
            price,
            stock,
            image,
            category
          )
          VALUES
          (
            \$1,
            \$2,
            \$3,
            \$4,
            \$5,
            \$6
          )
          RETURNING
            id,
            name,
            description,
            price,
            stock,
            image,
            category,
            created_at,
            updated_at
        '''),
        parameters: [
          product.name,
          product.description,
          product.price,
          product.stock,
          product.image,
          product.category,
        ],
      );

      return mapProduct(
        result.first,
      );
    } catch (e) {
      throw Exception(
        'Create product error: $e',
      );
    }
  }

  // =====================================================
  // UPDATE PRODUCT
  // =====================================================

  Future<Product> updateProduct(
    Product product,
  ) async {
    try {
      final connection =
          Database.connection;

      final result =
          await connection.execute(
        Sql('''
          UPDATE products
          SET
            name = \$1,
            description = \$2,
            price = \$3,
            stock = \$4,
            image = \$5,
            category = \$6,
            updated_at = CURRENT_TIMESTAMP
          WHERE id = \$7
          RETURNING
            id,
            name,
            description,
            price,
            stock,
            image,
            category,
            created_at,
            updated_at
        '''),
        parameters: [
          product.name,
          product.description,
          product.price,
          product.stock,
          product.image,
          product.category,
          product.id,
        ],
      );

      if (result.isEmpty) {
        throw Exception(
          'Product not found',
        );
      }

      return mapProduct(
        result.first,
      );
    } catch (e) {
      throw Exception(
        'Update product error: $e',
      );
    }
  }

  // =====================================================
  // DELETE PRODUCT
  // =====================================================

  Future<bool> deleteProduct(
    int id,
  ) async {
    try {
      final connection =
          Database.connection;

      final result =
          await connection.execute(
        Sql('''
          DELETE FROM products
          WHERE id = \$1
          RETURNING id
        '''),
        parameters: [id],
      );

      return result.isNotEmpty;
    } catch (e) {
      throw Exception(
        'Delete product error: $e',
      );
    }
  }
}