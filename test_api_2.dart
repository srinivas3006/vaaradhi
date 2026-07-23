import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

void main() async {
  final dio = Dio();
  final urls = [
    'https://incite-backend.onrender.com/api/v1/ads/?placement_zone=feed',
    'https://incite-backend.onrender.com/api/v1/posters/',
    'https://incite-backend.onrender.com/api/v1/posters/?category=feed',
    'https://incite-backend.onrender.com/api/v1/quotes/random/',
  ];

  for (final url in urls) {
    debugPrint('Fetching: $url');
    try {
      final response = await dio.get(url);
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Data: ${response.data}');
    } on DioException catch (e) {
      debugPrint('DioError: ${e.type} -> ${e.message}');
      debugPrint('Response Status: ${e.response?.statusCode}');
    }
    debugPrint('-----------------------------------------');
  }
}
