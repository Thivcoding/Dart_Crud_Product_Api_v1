import 'package:product_api_dart/controllers/product_controller.dart';
import 'package:shelf_router/shelf_router.dart';

Router productRoutes() {
  
  final router = Router();
  final controller = ProductController();

  // GET /products
  router.get('/', controller.getAllProducts);

  // GET BY ID /products/<id>
  router.get('/<id>', controller.getProductById);

  // Create Product
  router.post('/', controller.createProduct);

  // Update Product By Id
  router.put('/<id>', controller.updateProduct);

  // Delete Product By Id
  router.delete('/<id>', controller.deleteProduct);

  return router;
}
