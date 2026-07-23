import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/features/home/data/models.dart';
import 'package:varadhi/features/bookmarks/data/bookmarks_repository.dart';

class SavedArticlesCubit extends Cubit<List<Article>> {
  final BookmarksRepository repository;
  bool isLoaded = false;

  SavedArticlesCubit({required this.repository}) : super([]) {
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    try {
      final response = await repository.fetchBookmarks();
      isLoaded = true;
      emit(response);
    } catch (e) {
      debugPrint('Failed to load bookmarks: $e');
    }
  }

  bool isSaved(String id, {bool? initialIsBookmarked}) {
    final existsInState = state.any((article) => article.id == id);
    if (existsInState) return true;
    if (isLoaded) return false;
    return initialIsBookmarked == true;
  }

  Future<void> toggleSave(Article article) async {
    final bool currentlySaved = isSaved(article.id, initialIsBookmarked: article.isBookmarked);
    
    // Optimistic UI update
    if (currentlySaved) {
      final newState = state.where((a) => a.id != article.id).toList();
      emit(newState);
    } else {
      final updatedArticle = article.copyWith(isBookmarked: true);
      final newState = List<Article>.from(state.where((a) => a.id != article.id))..add(updatedArticle);
      emit(newState);
    }

    try {
      await repository.toggleBookmark(article.id);
    } catch (e) {
      debugPrint('Failed to toggle bookmark: $e');
      // Revert optimistic update on failure by reloading
      loadBookmarks();
    }
  }
}
