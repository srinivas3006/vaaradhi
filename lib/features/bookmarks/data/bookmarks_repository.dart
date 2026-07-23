import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bookmarks_remote_datasource.dart';
import '../../home/data/models.dart';
import '../../../core/network/response_parser.dart';

class BookmarksRepository {
  final BookmarksRemoteDataSource remote;
  static const _cacheKey = 'cached_bookmarks';
  
  BookmarksRepository({required this.remote});

  Future<List<Article>> fetchBookmarks() async {
    try {
      final resp = await remote.fetchBookmarks();
      try {
        if (kDebugMode) debugPrint('Bookmarks Request: ${resp.requestOptions.method} ${resp.requestOptions.path}');
        if (kDebugMode) debugPrint('Bookmarks Response [status=${resp.statusCode}] type=${resp.data.runtimeType}');
      } catch (_) {}
      if (resp.statusCode == 200) {
        final parsed = parseListResponse(resp);
        final List<Article> articles = [];
        final List<Map<String, dynamic>> rawArticleMaps = [];
        for (final item in parsed) {
          final map = Map<String, dynamic>.from(item as Map);
          if (map.containsKey('article') && map['article'] is Map) {
              final artMap = Map<String, dynamic>.from(map['article']);
              artMap['is_bookmarked'] = true;
              rawArticleMaps.add(artMap);
              articles.add(Article.fromJson(artMap));
            } else {
              rawArticleMaps.add(map);
              articles.add(Article.fromJson(map));
            }
        }
        
        // Cache the articles for offline use
        final prefs = await SharedPreferences.getInstance();
        final cachedJson = jsonEncode(rawArticleMaps);
        await prefs.setString(_cacheKey, cachedJson);
        
        return articles;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to fetch remote bookmarks, loading from cache: $e');
    }
    
    // Fallback to cache
    final prefs = await SharedPreferences.getInstance();
    final cachedStr = prefs.getString(_cacheKey);
    if (cachedStr != null) {
      try {
        final List<dynamic> decoded = jsonDecode(cachedStr);
        return decoded.map((e) => Article.fromJson(Map<String, dynamic>.from(e))).toList().cast<Article>();
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to parse cached bookmarks: $e');
      }
    }
    
    return [];
  }

  Future<void> removeBookmark(String id) async {
    await remote.removeBookmark(id);
  }

  Future<void> toggleBookmark(String id) async {
    await remote.toggleBookmark(id);
  }
}
