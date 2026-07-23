import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';
import '../features/polls/data/polls_remote_datasource.dart';
import '../features/polls/data/polls_repository.dart';

final pollsRemoteProvider = Provider<PollsRemoteDataSource>((ref) {
  return PollsRemoteDataSource(apiClient: ref.read(apiClientProvider));
});

final pollsRepositoryProvider = Provider<PollsRepository>((ref) {
  return PollsRepository(
    remote: ref.read(pollsRemoteProvider),
    apiClient: ref.read(apiClientProvider),
  );
});
