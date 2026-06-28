import 'package:equatable/equatable.dart';
import 'package:varadhi/core/models/article.dart';

abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  final List<Article> results;
  final String query;
  final int page;
  final bool hasReachedMax;
  final bool isFetchingMore;

  const SearchLoaded({
    required this.results,
    required this.query,
    required this.page,
    required this.hasReachedMax,
    this.isFetchingMore = false,
  });

  SearchLoaded copyWith({
    List<Article>? results,
    String? query,
    int? page,
    bool? hasReachedMax,
    bool? isFetchingMore,
  }) {
    return SearchLoaded(
      results: results ?? this.results,
      query: query ?? this.query,
      page: page ?? this.page,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
    );
  }

  @override
  List<Object?> get props => [results, query, page, hasReachedMax, isFetchingMore];
}

class SearchError extends SearchState {
  final String message;

  const SearchError(this.message);

  @override
  List<Object?> get props => [message];
}
