import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/core/repositories/article_repository.dart';
import 'news_event.dart';
import 'news_state.dart';

class NewsBloc extends Bloc<NewsEvent, NewsState> {
  final ArticleRepository articleRepository;
  String? currentCategory;

  NewsBloc({required this.articleRepository}) : super(NewsInitial()) {
    on<FetchHomeNews>((event, emit) async {
      currentCategory = event.category;
      emit(NewsLoading());
      try {
        final response = await articleRepository.getFeed(
          category: currentCategory,
          pageSize: 20,
        );
        emit(NewsLoaded(
          articles: response.data ?? [],
          nextCursor: response.meta?.next,
        ));
      } catch (e) {
        emit(NewsError(e.errorMessage));
      }
    });

    on<LoadMoreNews>((event, emit) async {
      final currentState = state;
      if (currentState is NewsLoaded && !currentState.isFetchingMore && currentState.nextCursor != null) {
        emit(currentState.copyWith(isFetchingMore: true));
        try {
          final response = await articleRepository.getFeed(
            cursor: currentState.nextCursor,
            category: currentCategory,
            pageSize: 20,
          );
          
          final newArticles = List.of(currentState.articles);
          
          for (final article in response.data ?? []) {
            if (!newArticles.any((a) => a.id == article.id)) {
              newArticles.add(article);
            }
          }
          emit(NewsLoaded(
            articles: newArticles,
            nextCursor: response.meta?.next,
            isFetchingMore: false,
          ));
        } catch (e) {
          emit(currentState.copyWith(isFetchingMore: false));
          // Optionally emit an error side-effect if your UI supports it, 
          // without destroying the existing loaded list
        }
      }
    });
  }
}
