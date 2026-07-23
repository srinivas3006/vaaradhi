import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';
import '../features/ads/data/datasources/ads_remote_datasource.dart';
import '../features/ads/data/repositories/ads_repository.dart';

final adsRemoteProvider = Provider<AdsRemoteDataSource>((ref) {
  return AdsRemoteDataSource(apiClient: ref.read(apiClientProvider));
});

final adsRepositoryProvider = Provider<AdsRepository>((ref) {
  return AdsRepository(remote: ref.read(adsRemoteProvider));
});
