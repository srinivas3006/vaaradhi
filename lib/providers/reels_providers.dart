import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';
import '../features/reels/data/video_remote_datasource.dart';
import '../features/reels/data/video_repository.dart';

final videoRemoteProvider = Provider<VideoRemoteDataSource>((ref) {
  return VideoRemoteDataSource(apiClient: ref.read(apiClientProvider));
});

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  return VideoRepository(remote: ref.read(videoRemoteProvider));
});
