import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/models/article.dart';
import 'package:varadhi/core/repositories/article_repository.dart';
import 'article_detail_state.dart';

class ArticleDetailCubit extends Cubit<ArticleDetailState> {
  final ArticleRepository repository;

  ArticleDetailCubit({required this.repository}) : super(ArticleDetailInitial());

  // Global session reactions
  final Map<String, String> _sessionReactions = {};

  Future<void> fetchArticleDetail(Article initialArticle) async {
    // Show current article while fetching details
    emit(ArticleDetailLoaded(article: initialArticle, reactions: Map.from(_sessionReactions)));
    
    if (initialArticle.content.isEmpty && initialArticle.slug.isNotEmpty) {
      try {
        final response = await repository.getArticleDetail(initialArticle.slug);
        if (response.data != null) {
          emit(ArticleDetailLoaded(article: response.data!, reactions: Map.from(_sessionReactions)));
        }
      } catch (e) {
        // Silently fail and keep initial article
      }
    }
  }

  void toggleReaction(String articleId, String reactionType) {
    if (_sessionReactions[articleId] == reactionType) {
      _sessionReactions.remove(articleId);
    } else {
      _sessionReactions[articleId] = reactionType;
    }
    
    if (state is ArticleDetailLoaded) {
      emit((state as ArticleDetailLoaded).copyWith(reactions: Map.from(_sessionReactions)));
    }
  }
}
