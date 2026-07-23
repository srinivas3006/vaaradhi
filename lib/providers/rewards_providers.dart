import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';
import '../features/rewards/data/datasources/rewards_remote_datasource.dart';
import '../features/rewards/data/repositories/rewards_repository.dart';

final rewardsRemoteProvider = Provider<RewardsRemoteDataSource>((ref) {
  return RewardsRemoteDataSource(apiClient: ref.read(apiClientProvider));
});

final rewardsRepositoryProvider = Provider<RewardsRepository>((ref) {
  return RewardsRepository(remote: ref.read(rewardsRemoteProvider));
});
