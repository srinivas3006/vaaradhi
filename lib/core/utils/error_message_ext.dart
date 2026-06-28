import 'package:dio/dio.dart';

extension ErrorMessageExt on Object {
  String get errorMessage {
    if (this is DioException) {
      final e = this as DioException;
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Connection timed out. Please check your internet connection and try again.';
        case DioExceptionType.connectionError:
          return 'No internet connection. Please check your network settings.';
        case DioExceptionType.badResponse:
          final data = e.response?.data;
          if (data != null && data is Map<String, dynamic>) {
            if (data['message'] != null) return data['message'].toString();
            if (data['error'] != null) return data['error'].toString();
            if (data['detail'] != null) return data['detail'].toString();
          }
          return 'Server error. Please try again later.';
        default:
          return 'Something went wrong. Please try again.';
      }
    }
    return toString();
  }

  String? get errorImage {
    if (this is DioException) {
      final e = this as DioException;
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return 'assets/no_connection.jpg';
        default:
          return null;
      }
    }
    final errStr = toString().toLowerCase();
    if (errStr.contains('socketexception') || errStr.contains('network') || errStr.contains('connection')) {
      return 'assets/no_connection.jpg';
    }
    return null;
  }
}
