import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/providers/home_providers.dart';
import 'package:varadhi/features/home/data/models.dart';

class FeedState {
  final List<Article> articles;
  final bool isLoading;
  final bool hasMore;
  final int page;
  final String? nextCursor;
  final String? error;
  final String? categoryId;
  final String? district;
  final String? state;
  final String? city;
  final String? subdistrict;
  final String? village;
  final String? scope;
  final String? lang;
  final bool? breaking;
  final bool? blog;

  FeedState({
    this.articles = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.page = 1,
    this.nextCursor,
    this.error,
    this.categoryId,
    this.district,
    this.state,
    this.city,
    this.subdistrict,
    this.village,
    this.scope,
    this.lang,
    this.breaking,
    this.blog,
  });

  FeedState copyWith({
    List<Article>? articles,
    bool? isLoading,
    bool? hasMore,
    int? page,
    String? nextCursor,
    String? error,
    String? categoryId,
    String? district,
    String? state,
    String? city,
    String? subdistrict,
    String? village,
    String? scope,
    String? lang,
    bool? breaking,
    bool? blog,
  }) {
    return FeedState(
      articles: articles ?? this.articles,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      nextCursor: nextCursor ?? this.nextCursor,
      error: error,
      categoryId: categoryId ?? this.categoryId,
      district: district ?? this.district,
      state: state ?? this.state,
      city: city ?? this.city,
      subdistrict: subdistrict ?? this.subdistrict,
      village: village ?? this.village,
      scope: scope ?? this.scope,
      lang: lang ?? this.lang,
      breaking: breaking ?? this.breaking,
      blog: blog ?? this.blog,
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
    String? subdistrict,
    String? village,
    String? scope,
    String? lang,
    bool? breaking,
    bool? blog,
  }) async {
    state = state.copyWith(
      articles: [],
      isLoading: true,
      page: 1,
      nextCursor: null,
      error: null,
      categoryId: categoryId,
      district: district,
      state: stateName,
      city: city,
      scope: scope,
      subdistrict: subdistrict,
      village: village,
      lang: lang,
      breaking: breaking,
      blog: blog,
    );
    try {
      final repository = ref.read(homeRepositoryProvider);
      final response = await repository.getFeed(
        cursor: null,
        category: categoryId,
        district: district,
        state: stateName,
        city: city,
        subdistrict: subdistrict,
        village: village,
        scope: scope,
        lang: lang,
        breaking: breaking,
      );
      
      final results = blog == true ? await repository.getBlogs(category: categoryId) : response.results;
      final nextCur = response.nextCursor;

      state = state.copyWith(
        articles: results,
        isLoading: false,
        hasMore: (nextCur != null && nextCur.isNotEmpty) || results.length >= 20,
        page: 2,
        nextCursor: nextCur,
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
      final cursorToUse = (state.nextCursor != null && state.nextCursor!.isNotEmpty)
          ? state.nextCursor
          : state.page.toString();

      final response = await repository.getFeed(
        cursor: cursorToUse,
        category: state.categoryId,
        district: state.district,
        state: state.state,
        city: state.city,
        subdistrict: state.subdistrict,
        village: state.village,
        scope: state.scope,
        lang: state.lang,
        breaking: state.breaking,
      );
      
      final results = state.blog == true 
          ? await repository.getBlogs(category: state.categoryId, offset: (state.page - 1) * 20) 
          : response.results;
      final nextCur = response.nextCursor;

      state = state.copyWith(
        articles: [...state.articles, ...results],
        isLoading: false,
        hasMore: (nextCur != null && nextCur.isNotEmpty) || results.length >= 20,
        page: state.page + 1,
        nextCursor: nextCur,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.errorMessage);
    }
  }

  void updateArticle(Article updatedArticle) {
    final index = state.articles.indexWhere((a) => a.id == updatedArticle.id);
    if (index != -1) {
      final newArticles = List<Article>.from(state.articles);
      newArticles[index] = updatedArticle;
      state = state.copyWith(articles: newArticles);
    }
  }
}

final feedNotifierProvider = NotifierProvider<FeedNotifier, FeedState>(() {
  return FeedNotifier();
});

final locationFeedNotifierProvider = NotifierProvider<FeedNotifier, FeedState>(
  () {
    return FeedNotifier();
  },
);
