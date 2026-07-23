import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';
import '../features/epaper/data/epaper_remote_datasource.dart';
import '../features/epaper/data/epaper_repository.dart';

final epaperRemoteProvider = Provider<EpaperRemoteDataSource>((ref) {
  return EpaperRemoteDataSource(apiClient: ref.read(apiClientProvider));
});

final epaperRepositoryProvider = Provider<EpaperRepository>((ref) {
  return EpaperRepository(remote: ref.read(epaperRemoteProvider));
});
