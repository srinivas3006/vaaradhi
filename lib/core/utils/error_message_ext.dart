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
          final status = e.response?.statusCode;
          
          if (data != null && data is Map) {
            // Standard backend envelope: {"data": null, "meta": {}, "errors": {"code": 400, "message": "...", "details": {...}}}
            if (data['errors'] != null) {
              final errors = data['errors'];
              if (errors is Map) {
                final details = errors['details'];
                if (details is Map && details.isNotEmpty) {
                  final List<String> detailMsgs = [];
                  details.forEach((k, v) {
                    if (v is List && v.isNotEmpty) {
                      detailMsgs.add(v.first.toString());
                    } else if (v is String && v.isNotEmpty) {
                      detailMsgs.add(v);
                    }
                  });
                  if (detailMsgs.isNotEmpty) {
                    return detailMsgs.join('\n');
                  }
                } else if (details is String && details.isNotEmpty) {
                  return details;
                }

                final msg = errors['message']?.toString();
                if (msg != null && msg.isNotEmpty && msg != 'An error occurred.') {
                  return msg;
                }
              } else if (errors is List && errors.isNotEmpty) {
                return errors.map((e) => e.toString()).join(', ');
              } else if (errors is String && errors.isNotEmpty) {
                return errors;
              }
            }

            // Standard DRF field errors or direct message keys
            final List<String> messages = [];
            data.forEach((key, value) {
              if (key == 'data' || key == 'meta' || key == 'errors') return;
              if (value is List && value.isNotEmpty) {
                messages.add(value.first.toString());
              } else if (value is String && key != 'code' && value.isNotEmpty) {
                messages.add(value);
              }
            });
            if (messages.isNotEmpty) {
              return messages.join('\n');
            }

            if (data['message'] != null && data['message'].toString().isNotEmpty) return data['message'].toString();
            if (data['error'] != null && data['error'].toString().isNotEmpty) return data['error'].toString();
            if (data['detail'] != null && data['detail'].toString().isNotEmpty) return data['detail'].toString();
          }
          
          if (status == 401) return 'Session expired. Please log in again.';
          if (status == 403) return 'You do not have permission to perform this action.';
          if (status == 404) return 'The requested resource was not found.';
          if (status == 409) return 'A conflict occurred.';
          if (status == 429) return 'Too many requests. Please try again later.';
          if (status != null && status >= 500) return 'Server error. Please try again later.';
          
          return 'An error occurred. Please try again.';
        default:
          return 'Something went wrong. Please try again.';
      }
    }
    final str = toString();
    if (str.startsWith('Exception: ')) {
      return str.substring('Exception: '.length);
    }
    return str;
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
