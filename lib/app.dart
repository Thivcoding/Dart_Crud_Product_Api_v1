import 'package:product_api_dart/configs/app_config.dart';
import 'package:product_api_dart/routes/app_router.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';

Future<void> startApp() async {
  // =====================================================
  // 1. CREATE MIDDLEWARE PIPELINE
  // =====================================================

  final handler = Pipeline()
      .addMiddleware(
        logRequests(),
      )
      .addHandler(
        createRouter(),
      );

  // =====================================================
  // 2. START HTTP SERVER
  // =====================================================

  final server = await serve(
    handler,
    AppConfig.host,
    AppConfig.port,
  );

  // =====================================================
  // 3. SERVER INFORMATION
  // =====================================================

  print(
    '====================================',
  );

  print(
    '🚀 Server Started Successfully',
  );

  print(
    '📱 App: ${AppConfig.appName}',
  );

  print(
    '🌐 URL: '
    'http://${server.address.host}:${server.port}',
  );

  print(
    '====================================',
  );
}