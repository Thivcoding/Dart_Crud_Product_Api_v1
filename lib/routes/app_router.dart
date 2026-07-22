import 'package:product_api_dart/routes/product_router.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart';

Router createRouter() {
  final router = Router();

  // =====================================================
  // HOME
  // =====================================================

  router.get(
    '/',
    (request) {
      return Response.ok(
        'Welcome to Product API',
      );
    },
  );

  // =====================================================
  // STATIC IMAGE FILES
  // =====================================================

  router.mount(
    '/uploads/products/',
    createStaticHandler(
      'uploads/products',
      defaultDocument: null,
    ),
  );

  // =====================================================
  // PRODUCT ROUTES
  // =====================================================

  router.mount(
    '/products/',
    productRoutes(),
  );

  return router;
}