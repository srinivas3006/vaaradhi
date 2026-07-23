import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/features/home/data/home_repository.dart';
import 'package:varadhi/features/home/data/models.dart';
import 'article_detail_state.dart';

class ArticleDetailCubit extends Cubit<ArticleDetailState> {
  final HomeRepository repository;

  ArticleDetailCubit({required this.repository}) : super(ArticleDetailInitial());

  // Global session reactions
  final Map<String, String> _sessionReactions = {};

  Future<void> fetchArticleDetail(Article initialArticle) async {
    // Show current article while fetching details
    emit(ArticleDetailLoaded(article: initialArticle, reactions: Map.from(_sessionReactions)));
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
