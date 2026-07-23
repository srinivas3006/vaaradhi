import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';
import '../features/home/data/home_remote_datasource.dart';
import '../features/home/data/home_repository.dart';
import '../features/home/data/models.dart';
import 'ads_providers.dart';
import 'polls_providers.dart';
import '../features/ads/data/models/ad_model.dart';
import '../features/polls/models.dart';
import '../features/reels/models.dart';

final homeRemoteProvider = Provider<HomeRemoteDataSource>((ref) {
  return HomeRemoteDataSource(apiClient: ref.read(apiClientProvider));
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(
    remote: ref.read(homeRemoteProvider),
    storage: ref.read(secureStorageProvider),
  );
});

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  final repository = ref.watch(homeRepositoryProvider);
  return repository.getCategories();
});

final liveUpdatesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(homeRepositoryProvider).getLiveNews();
});

final breakingVideosProvider = FutureProvider.autoDispose<List<VideoItem>>((
  ref,
) async {
  final homeRepo = ref.watch(homeRepositoryProvider);
  final paginated = await homeRepo.getFeed(breaking: true, pageSize: 20);
  return paginated.results.map((art) {
    return VideoItem(
      id: art.id,
      title: art.title,
      url: art.sourceUrl ?? '',
      thumbnail: art.imageUrl,
      isLive: false,
      sourceName: art.categoryName ?? art.sourceName ?? 'Breaking',
    );
  }).toList();
});

final mixedFeedProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final adsRepo = ref.watch(adsRepositoryProvider);
  final pollsRepo = ref.watch(pollsRepositoryProvider);
  final homeRepo = ref.watch(homeRepositoryProvider);

  final results = await Future.wait([
    adsRepo.getAds(placementZone: 'feed').catchError((e) {
      debugPrint('Error fetching ads: $e');
      return <AdModel>[];
    }),
    pollsRepo.getPolls().catchError((e) {
      debugPrint('Error fetching polls: $e');
      return <Poll>[];
    }),
    homeRepo.getPosters().catchError((e) {
      debugPrint('Error fetching posters: $e');
      return <Map<String, dynamic>>[];
    }),
    homeRepo.getQuote().catchError((e) {
      debugPrint('Error fetching quote: $e');
      return <String, dynamic>{};
    }),
  ]);

  return {
    'ads': results[0],
    'polls': results[1],
    'posters': results[2],
    'quote': (results[3] as Map?)?.isEmpty == true ? null : results[3],
  };
});

final postersProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((
  ref,
) async {
  final homeRepo = ref.watch(homeRepositoryProvider);
  return homeRepo.getPosters();
});

final quotesProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((
  ref,
) async {
  final homeRepo = ref.watch(homeRepositoryProvider);
  return homeRepo.getQuote();
});
