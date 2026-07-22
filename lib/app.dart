import 'package:product_api_dart/configs/app_config.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:product_api_dart/routes/app_router.dart';

Future<void> startApp() async {
  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addHandler(createRouter());

  final server = await serve(handler, AppConfig.host, AppConfig.port);

  print('====================================');
  print('🚀 Server Started Successfully');
  print('${AppConfig.appName} running on ');
  print('🌐 http://${server.address.host}:${server.port}');
  print('====================================');
}
