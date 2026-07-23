import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/utils/error_message_ext.dart';
import 'package:varadhi/features/search/data/search_repository.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final SearchRepository repository;
  Timer? _debounce;

  SearchCubit({required this.repository}) : super(SearchInitial());
  
  String? _currentCategoryFilter;
  String? _currentLangFilter;

  void applyFilters({String? category, String? lang}) {
    _currentCategoryFilter = category;
    _currentLangFilter = lang;
    if (state is SearchLoaded) {
      final currentState = state as SearchLoaded;
      _performSearch(currentState.query);
    }
  }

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
      final response = await repository.search(
        q: query,
        category: _currentCategoryFilter,
        lang: _currentLangFilter,
      );
      final results = response.results;
      emit(SearchLoaded(
        results: results,
        query: query,
        page: 1,
        hasReachedMax: results.isEmpty || results.length < response.pageSize,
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
        // Since backend uses cursor we should ideally pass a cursor, but falling back to page logic internally
        final response = await repository.search(
          q: currentState.query,
          category: _currentCategoryFilter,
          lang: _currentLangFilter,
          cursor: nextPage.toString(), // Mocking cursor as page string for now
        );
        final newResults = response.results;
        
        emit(currentState.copyWith(
          results: List.of(currentState.results)..addAll(newResults),
          page: nextPage,
          hasReachedMax: newResults.isEmpty || newResults.length < response.pageSize,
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
