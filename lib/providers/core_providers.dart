import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/storage/secure_storage_service.dart';
import '../features/auth/data/auth_remote_datasource.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/token_manager.dart';
import '../features/core/data/health_repository.dart';
import '../features/startup/data/startup_preferences.dart';

// -------------------------------------------------------
// Secure storage
// -------------------------------------------------------
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

// -------------------------------------------------------
// Auth-layer API client (no auth interceptor - used only by auth datasource)
// -------------------------------------------------------
final authApiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    baseUrl: AppConfig.backendBaseUrl,
    authInterceptor: InterceptorsWrapper(), // no-op for auth endpoints
  );
});

// -------------------------------------------------------
// Auth remote datasource (uses auth API client)
// -------------------------------------------------------
final authRemoteProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(apiClient: ref.read(authApiClientProvider));
});

// -------------------------------------------------------
// Token manager
// -------------------------------------------------------
final tokenManagerProvider = Provider<TokenManager>((ref) {
  return TokenManager(
    storage: ref.read(secureStorageProvider),
    remote: ref.read(authRemoteProvider),
  );
});

// -------------------------------------------------------
// Auth repository
// -------------------------------------------------------
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    remote: ref.read(authRemoteProvider),
    tokenManager: ref.read(tokenManagerProvider),
  );
});

// -------------------------------------------------------
// Auth interceptor  (injects JWT + handles 401 refresh)
// -------------------------------------------------------
class AuthInterceptor extends Interceptor {
  final TokenManager tokenManager;
  AuthInterceptor(this.tokenManager);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await tokenManager.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final path = err.requestOptions.path;
    if (err.response?.statusCode == 401 &&
        err.requestOptions.extra['_auth_retry'] != true &&
        !path.contains('auth/token/refresh')) {
      try {
        final refreshed = await tokenManager.refreshIfNeeded();
        if (refreshed) {
          final opts = err.requestOptions;
          opts.extra['_auth_retry'] = true;
          final token = await tokenManager.getAccessToken();
          opts.headers['Authorization'] = 'Bearer $token';
          // Use a fresh Dio (without interceptors) to avoid re-entering interceptors
          final retryDio = Dio(BaseOptions(
            baseUrl: opts.baseUrl,
            connectTimeout: opts.connectTimeout,
            receiveTimeout: opts.receiveTimeout,
            sendTimeout: opts.sendTimeout,
          ));
          final response = await retryDio.fetch(opts);
          return handler.resolve(response);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Auth interceptor retry failed: $e');
      }
    }
    handler.next(err);
  }
}

// -------------------------------------------------------
// Main API client (used by all feature datasources)
// -------------------------------------------------------
final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenManager = ref.read(tokenManagerProvider);
  return ApiClient(
    baseUrl: AppConfig.backendBaseUrl,
    authInterceptor: AuthInterceptor(tokenManager),
  );
});

// -------------------------------------------------------
// Health check
// -------------------------------------------------------
final healthRepositoryProvider = Provider<HealthRepository>((ref) {
  return HealthRepository(apiClient: ref.read(apiClientProvider));
});

// -------------------------------------------------------
// Startup preferences
// -------------------------------------------------------
final startupPreferencesProvider = Provider<StartupPreferences>((ref) {
  return StartupPreferences();
});
