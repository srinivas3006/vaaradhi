import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_endpoints.dart';
import '../config/app_constants.dart';

import '../utils/device_info_util.dart';

class JwtInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;
  final Dio _dio;

  JwtInterceptor(this._secureStorage, this._dio);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final accessToken = await _secureStorage.getAccessToken();
    
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    // Globally inject Accept-Language header
    try {
      final prefs = await SharedPreferences.getInstance();
      final lang = prefs.getString('selected_language') ?? 'te';
      options.headers['Accept-Language'] = lang;
    } catch (_) {}
    
    return handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Handle token refresh
      final newAccessToken = await _refreshToken();
      if (newAccessToken != null) {
        // Retry the request
        try {
          final opts = err.requestOptions;
          opts.headers['Authorization'] = 'Bearer $newAccessToken';
          
          final response = await _dio.request(
            opts.path,
            options: Options(
              method: opts.method,
              headers: opts.headers,
            ),
            data: opts.data,
            queryParameters: opts.queryParameters,
          );
          
          return handler.resolve(response);
        } catch (e) {
          return handler.next(err);
        }
      } else {
        // Token refresh failed, user needs to re-login
        // We can emit an event or use a callback to navigate to login screen
        await _secureStorage.clearTokens();
      }
    }
    
    return handler.next(err);
  }

  Future<String?> _refreshToken() async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null) return null;

    try {
      // Create a new Dio instance to avoid interceptor loop
      final refreshDio = Dio(BaseOptions(baseUrl: AppConstants.apiBaseUrl));
      
      final deviceInfo = await DeviceInfoUtil.getDeviceInfo();
      
      final response = await refreshDio.post(
        ApiEndpoints.refreshToken,
        data: {
          'refresh': refreshToken,
          'device_id': deviceInfo.deviceId,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (data != null && data['access'] != null) {
          final newAccess = data['access'];
          // Keep existing refresh if server doesn't return a new one
          final newRefresh = data['refresh'] ?? refreshToken;
          
          await _secureStorage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );
          
          return newAccess;
        }
      }
    } catch (e) {
      // Refresh failed
      return null;
    }
    return null;
  }
}
