import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/core/repositories/article_repository.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final ArticleRepository repository;
  Timer? _debounce;

  SearchCubit({required this.repository}) : super(SearchInitial());

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.trim().isEmpty) {
      emit(SearchInitial());
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(query.trim());
    });
  }

  Future<void> _performSearch(String query) async {
    emit(SearchLoading());
    try {
      final response = await repository.searchArticles(query, page: 1);
      final results = response.data ?? [];
      emit(SearchLoaded(
        results: results,
        query: query,
        page: 1,
        hasReachedMax: results.isEmpty || response.meta?.next == null,
      ));
    } catch (e) {
      emit(SearchError(e.errorMessage));
    }
  }

  Future<void> fetchNextPage() async {
    final currentState = state;
    if (currentState is SearchLoaded && !currentState.hasReachedMax && !currentState.isFetchingMore) {
      emit(currentState.copyWith(isFetchingMore: true));
      try {
        final nextPage = currentState.page + 1;
        final response = await repository.searchArticles(currentState.query, page: nextPage);
        final newResults = response.data ?? [];
        
        emit(currentState.copyWith(
          results: List.of(currentState.results)..addAll(newResults),
          page: nextPage,
          hasReachedMax: newResults.isEmpty || response.meta?.next == null,
          isFetchingMore: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(isFetchingMore: false));
      }
    }
  }

  void clearSearch() {
    emit(SearchInitial());
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
