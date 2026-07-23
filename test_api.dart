import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

void main() async {
  final dio = Dio();
  final urls = [
    'https://incite-backend.onrender.com/api/v1/ads/',
    'https://incite-backend.onrender.com/api/v1/posters/',
    'https://incite-backend.onrender.com/api/v1/quotes/random/',
    'https://incite-backend.onrender.com/api/v1/polls/',
  ];

  for (final url in urls) {
    debugPrint('Testing with Auth header: $url');
    try {
      final response = await dio.get(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer dummy_token_123',
          },
        ),
      );
      debugPrint('With Auth - Status: ${response.statusCode}');
    } on DioException catch (e) {
      debugPrint('With Auth - DioError: ${e.type} -> ${e.message}');
      debugPrint('With Auth - Response Status: ${e.response?.statusCode}');
      debugPrint('With Auth - Response Data: ${e.response?.data}');
    }
    debugPrint('-----------------------------------------');
  }
}
