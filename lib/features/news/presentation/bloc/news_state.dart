import 'package:equatable/equatable.dart';
import 'package:varadhi/core/models/unified_feed_item.dart';

abstract class NewsState extends Equatable {
  const NewsState();
  
  @override
  List<Object?> get props => [];
}

class NewsInitial extends NewsState {}

class NewsLoading extends NewsState {}

class NewsLoaded extends NewsState {
  final List<UnifiedFeedItem> articles;
  final String? nextCursor;
  final bool isFetchingMore;

  const NewsLoaded({
    required this.articles,
    this.nextCursor,
    this.isFetchingMore = false,
  });

  @override
  List<Object?> get props => [articles, nextCursor, isFetchingMore];

  NewsLoaded copyWith({
    List<UnifiedFeedItem>? articles,
    String? nextCursor,
    bool? isFetchingMore,
    bool clearCursor = false,
  }) {
    return NewsLoaded(
      articles: articles ?? this.articles,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
    );
  }
}

class NewsError extends NewsState {
  final String message;
  const NewsError(this.message);

  @override
  List<Object> get props => [message];
}
