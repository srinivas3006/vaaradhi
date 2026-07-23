import 'package:equatable/equatable.dart';
import 'package:varadhi/features/home/data/models.dart';

abstract class ArticleDetailState extends Equatable {
  const ArticleDetailState();

  @override
  List<Object?> get props => [];
}

class ArticleDetailInitial extends ArticleDetailState {}

class ArticleDetailLoading extends ArticleDetailState {}

class ArticleDetailLoaded extends ArticleDetailState {
  final Article article;
  final Map<String, String> reactions; // map of articleId -> 'like' or 'dislike'

  const ArticleDetailLoaded({
    required this.article,
    this.reactions = const {},
  });

  ArticleDetailLoaded copyWith({
    Article? article,
    Map<String, String>? reactions,
  }) {
    return ArticleDetailLoaded(
      article: article ?? this.article,
      reactions: reactions ?? this.reactions,
    );
  }

  @override
  List<Object?> get props => [article, reactions];
}

class ArticleDetailError extends ArticleDetailState {
  final String message;

  const ArticleDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
