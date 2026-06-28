import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import '../providers/home_provider.dart';
import '../../data/models/article_model.dart';

class FeedState {
  final List<ArticleModel> articles;
  final bool isLoading;
  final bool hasMore;
  final int page;
  final String? error;
  final String? categoryId;
  final String? district;
  final String? state;
  final String? city;

  FeedState({
    this.articles = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.page = 1,
    this.error,
    this.categoryId,
    this.district,
    this.state,
    this.city,
  });

  FeedState copyWith({
    List<ArticleModel>? articles,
    bool? isLoading,
    bool? hasMore,
    int? page,
    String? error,
    String? categoryId,
    String? district,
    String? state,
    String? city,
  }) {
    return FeedState(
      articles: articles ?? this.articles,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      error: error,
      categoryId: categoryId ?? this.categoryId,
      district: district ?? this.district,
      state: state ?? this.state,
      city: city ?? this.city,
    );
  }
}

class FeedNotifier extends Notifier<FeedState> {
  @override
  FeedState build() {
    return FeedState();
  }

  Future<void> fetchFirstPage({
    String? categoryId,
    String? district,
    String? stateName,
    String? city,
  }) async {
    state = state.copyWith(
      isLoading: true,
      page: 1,
      error: null,
      categoryId: categoryId,
      district: district,
      state: stateName,
      city: city,
    );
    try {
      final repository = ref.read(homeRepositoryProvider);
      final response = await repository.fetchFeed(
        page: 1,
        categoryId: categoryId,
        district: district,
        state: stateName,
        city: city,
      );
      state = state.copyWith(
        articles: response.results,
        isLoading: false,
        hasMore: response.results.length == response.pageSize,
        page: 2,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.errorMessage);
    }
  }

  Future<void> fetchNextPage() async {
    if (state.isLoading || !state.hasMore) return;
    
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repository = ref.read(homeRepositoryProvider);
      final response = await repository.fetchFeed(
        page: state.page,
        categoryId: state.categoryId,
        district: state.district,
        state: state.state,
        city: state.city,
      );
      state = state.copyWith(
        articles: [...state.articles, ...response.results],
        isLoading: false,
        hasMore: response.results.length == response.pageSize,
        page: state.page + 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.errorMessage);
    }
  }
}

final feedNotifierProvider = NotifierProvider<FeedNotifier, FeedState>(() {
  return FeedNotifier();
});

final locationFeedNotifierProvider = NotifierProvider<FeedNotifier, FeedState>(() {
  return FeedNotifier();
});
