import 'package:product_api_dart/app.dart';
import 'package:product_api_dart/database/database_connection.dart';

Future<void> main() async {
  try {
    // Connect Database
    await Database.connect();

    print('✅ Database Connected');

    // Start Server
    await startApp();
  } catch (e) {
    print('❌ Server Failed');
    print(e);
  }
}