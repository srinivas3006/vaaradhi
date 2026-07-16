import 'package:get_it/get_it.dart';
import '../network/api_client.dart';
import '../repositories/article_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/ugc_repository.dart';
import '../repositories/location_repository.dart';
import '../repositories/admin_ugc_repository.dart';

final sl = GetIt.instance;

void setupLocator() {
  // Network
  sl.registerLazySingleton<ApiClient>(() => ApiClient());

  // Repositories
  sl.registerLazySingleton<ArticleRepository>(
    () => ArticleRepository(apiClient: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(apiClient: sl()),
  );
  sl.registerLazySingleton<UgcRepository>(
    () => UgcRepository(apiClient: sl()),
  );
  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepository(apiClient: sl()),
  );
  sl.registerLazySingleton<AdminUgcRepository>(
    () => AdminUgcRepository(apiClient: sl()),
  );
}
