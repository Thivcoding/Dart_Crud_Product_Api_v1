import 'dart:convert';

import 'package:shelf/shelf.dart';

class ApiResponse {
  // ==========================================
  // SUCCESS
  // ==========================================

  static Response success({
    int statusCode = 200,
    String message = 'Success',
    dynamic data,
  }) {
    return Response(
      statusCode,
      body: jsonEncode({
        'success': true,
        'message': message,
        'data': data,
      }),
      headers: {
        'Content-Type': 'application/json',
      },
    );
  }

  // ==========================================
  // ERROR
  // ==========================================

  static Response error({
    int statusCode = 500,
    String message = 'Internal Server Error',
  }) {
    return Response(
      statusCode,
      body: jsonEncode({
        'success': false,
        'message': message,
      }),
      headers: {
        'Content-Type': 'application/json',
      },
    );
  }
}