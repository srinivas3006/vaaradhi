import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/article.dart';
import '../repositories/article_repository.dart';
import '../storage/secure_storage_service.dart';

class SavedArticlesCubit extends Cubit<List<Article>> {
  final ArticleRepository repository;
  final SecureStorageService secureStorage;

  SavedArticlesCubit({required this.repository, required this.secureStorage}) : super([]) {
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    try {
      final token = await secureStorage.getAccessToken();
      if (token == null || token.isEmpty) return;
      final response = await repository.getBookmarks();
      emit(response.data ?? []);
    } catch (e) {
      debugPrint('Failed to load bookmarks: $e');
    }
  }

  bool isSaved(String id) {
    return state.any((article) => article.id == id);
  }

  Future<void> toggleSave(Article article) async {
    final bool currentlySaved = isSaved(article.id);
    
    // Optimistic UI update
    if (currentlySaved) {
      final newState = state.where((a) => a.id != article.id).toList();
      emit(newState);
    } else {
      final newState = List<Article>.from(state)..add(article);
      emit(newState);
    }

    try {
      await repository.toggleBookmark(article.slug);
    } catch (e) {
      debugPrint('Failed to toggle bookmark: $e');
      // Revert optimistic update on failure by reloading
      loadBookmarks();
    }
  }
}
