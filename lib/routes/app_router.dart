import 'package:product_api_dart/routes/product_router.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

Router createRouter() {
  final router = Router();

  // Home
  router.get('/', (request) {
    return Response.ok('Welcome to Product API');
  });

  // Product Routes
  router.mount('/products/', productRoutes());

  return router;
}