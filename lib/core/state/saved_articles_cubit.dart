import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article.dart';

class SavedArticlesCubit extends Cubit<List<Article>> {
  static const _storageKey = 'saved_articles_v2';

  SavedArticlesCubit() : super([]) {
    _loadSavedArticles();
  }

  Future<void> _loadSavedArticles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? data = prefs.getString(_storageKey);
      if (data != null) {
        final List<dynamic> jsonList = jsonDecode(data);
        final articles = jsonList
            .map((json) => Article.fromMap(Map<String, String>.from(json)))
            .toList();
        
        // Ensure no duplicates on load
        final uniqueArticles = <Article>[];
        final seenIds = <String>{};
        for (var article in articles) {
          if (!seenIds.contains(article.id)) {
            uniqueArticles.add(article);
            seenIds.add(article.id);
          }
        }
        emit(uniqueArticles);
      }
    } catch (e) {
      debugPrint('Failed to load saved articles: $e');
    }
  }

  Future<void> _saveToStorage(List<Article> articles) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = articles.map((a) => a.toMap()).toList();
      await prefs.setString(_storageKey, jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Failed to save articles: $e');
    }
  }

  bool isSaved(String id) {
    return state.any((article) => article.id == id);
  }

  void toggleSave(Article article) {
    if (isSaved(article.id)) {
      removeArticleById(article.id);
    } else {
      // Deduplicate and Add
      final newState = List<Article>.from(state);
      if (!newState.any((a) => a.id == article.id)) {
        newState.add(article);
        emit(newState);
        _saveToStorage(newState);
      }
    }
  }

  void removeArticleById(String id) {
    final newState = state.where((a) => a.id != id).toList();
    emit(newState);
    _saveToStorage(newState);
  }
}
