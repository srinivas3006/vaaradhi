import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';
import '../features/bookmarks/data/bookmarks_remote_datasource.dart';
import '../features/bookmarks/data/bookmarks_repository.dart';

final bookmarksRemoteProvider = Provider<BookmarksRemoteDataSource>((ref) {
  return BookmarksRemoteDataSource(apiClient: ref.read(apiClientProvider));
});

final bookmarksRepositoryProvider = Provider<BookmarksRepository>((ref) {
  return BookmarksRepository(remote: ref.read(bookmarksRemoteProvider));
});
