import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../network/jwt_interceptor.dart';
import '../config/app_constants.dart';
import '../storage/secure_storage_service.dart';
import '../repositories/article_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../repositories/ugc_repository.dart';
import '../services/location_service.dart';
import 'package:varadhi/features/polls/data/repositories/polls_repository.dart';

final sl = GetIt.instance;

void setupLocator() {
  // Core Services
  sl.registerLazySingleton<LocationService>(() => LocationService());
  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());

  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: const Duration(milliseconds: AppConstants.connectionTimeout),
        receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
        contentType: 'application/json',
      ),
    );
    dio.interceptors.add(JwtInterceptor(sl(), dio));
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
    return dio;
  });

  // Network (Legacy ApiClient if still used elsewhere)
  sl.registerLazySingleton<ApiClient>(() => ApiClient(dio: sl()));

  // Repositories
  sl.registerLazySingleton<ArticleRepository>(
    () => ArticleRepository(apiClient: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<UgcRepository>(
    () => UgcRepository(apiClient: sl()),
  );
  sl.registerLazySingleton<PollsRepository>(
    () => PollsRepository(apiClient: sl()),
  );
}
