import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';
import '../features/search/data/search_remote_datasource.dart';
import '../features/search/data/search_repository.dart';

final searchRemoteProvider = Provider<SearchRemoteDataSource>((ref) {
  return SearchRemoteDataSource(apiClient: ref.read(apiClientProvider));
});

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(
    remote: ref.read(searchRemoteProvider),
    storage: ref.read(secureStorageProvider),
  );
});
