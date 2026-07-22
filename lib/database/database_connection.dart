import 'package:postgres/postgres.dart';
import 'package:product_api_dart/configs/database_config.dart';

class Database {

  static late Connection connection;


  static Future<void> connect() async {

    try {

      connection = await Connection.open(

        Endpoint(
          host: DatabaseConfig.host,
          database: DatabaseConfig.database,
          username: DatabaseConfig.username,
          password: DatabaseConfig.password,
        ),

        settings: const ConnectionSettings(
          sslMode: SslMode.disable,
        ),

      );


      print("Db Connection success");


    } catch(e) {

      print("Database Error: $e");

    }

  }


}