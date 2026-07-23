import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';
import '../features/ugc/data/ugc_remote_datasource.dart';
import '../features/ugc/data/ugc_repository.dart';

final ugcRemoteProvider = Provider<UGCRemoteDataSource>((ref) {
  return UGCRemoteDataSource(apiClient: ref.read(apiClientProvider));
});

final ugcRepositoryProvider = Provider<UGCRepository>((ref) {
  return UGCRepository(
    remote: ref.read(ugcRemoteProvider),
    storage: ref.read(secureStorageProvider),
  );
});
