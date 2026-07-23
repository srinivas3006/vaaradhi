import 'dart:convert';
import 'package:flutter/foundation.dart';

import '../../../core/storage/secure_storage_service.dart';
import 'models.dart';
import 'home_remote_datasource.dart';
import '../../../core/network/response_parser.dart';
import '../../reels/models.dart';
import '../../epaper/models.dart';

class HomeRepository {
  final HomeRemoteDataSource remote;
  final SecureStorageService storage;
  final String sessionId = 'guest-${DateTime.now().millisecondsSinceEpoch}';

  static const _feedCacheKey = 'feed_cache_v1';

  HomeRepository({required this.remote, required this.storage});

  Future<PaginatedArticles> getFeed({
    int pageSize = 20,
    String? category,
    String? lang,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    double? latitude,
    double? longitude,
    String? scope,
    String? cursor,
    bool? breaking,
  }) async {
    final resp = await remote.fetchFeed(
      pageSize: pageSize,
      category: category,
      lang: lang,
      state: state,
      district: district,
      city: city,
      subdistrict: subdistrict,
      village: village,
      latitude: latitude,
      longitude: longitude,
      scope: scope,
      cursor: cursor,
      breaking: breaking,
    );
    try {
      if (kDebugMode) debugPrint('[REQUEST URL] ${resp.requestOptions.uri}');
    } catch (_) {}
    // Debug: log response shape
    try {
      // Print a short preview to avoid huge logs
      debugPrint('Feed Response [status=${resp.statusCode}]: ${resp.data.runtimeType}');
      debugPrint('Feed Response preview: ${resp.data is String ? resp.data.toString().substring(0, resp.data.toString().length > 400 ? 400 : resp.data.toString().length) : resp.data}');
    } catch (_) {}
    final Map<String, dynamic> body = ApiResponseParser.extractMap(resp);
    try {
      final parsed = PaginatedArticles.fromJson(body);
      if (kDebugMode) debugPrint('[ITEM COUNT] ${parsed.results.length}');
    } catch (_) {}
    // cache first page
    if (cursor == null && body.isNotEmpty) {
      try {
        await storage.write(_feedCacheKey, json.encode(body));
      } catch (_) {}
    }
    return PaginatedArticles.fromJson(body);
  }

  Future<List<Article>> getFeatured({
    String? state, 
    String? district, 
    String? city, 
    String? subdistrict, 
    String? village,
    String? lang,
    double? latitude, 
    double? longitude,
  }) async {
    final resp = await remote.fetchFeatured(
      state: state, 
      district: district, 
      city: city, 
      subdistrict: subdistrict,
      village: village,
      lang: lang,
      latitude: latitude, 
      longitude: longitude,
    );
    try {
      debugPrint('Featured Response [status=${resp.statusCode}]: ${resp.data.runtimeType}');
      debugPrint('Featured Response preview: ${resp.data is String ? resp.data.toString().substring(0, resp.data.toString().length > 400 ? 400 : resp.data.toString().length) : resp.data}');
    } catch (_) {}
    final parsed = ApiResponseParser.extractList(resp);
    return parsed.map((e) => Article.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Article> getArticleDetail(String slug) async {
    final resp = await remote.fetchArticleDetail(slug);
    _logEndpoint('Article detail ($slug)', resp);
    final map = ApiResponseParser.extractMap(resp);
    final data = map['data'] is Map ? Map<String, dynamic>.from(map['data']) : map;
    return Article.fromJson(data);
  }

  Future<List<CategoryModel>> getCategories() async {
    final resp = await remote.fetchCategories();
    try {
      debugPrint('Categories Response [status=${resp.statusCode}]: ${resp.data.runtimeType}');
      debugPrint('Categories Response preview: ${resp.data is String ? resp.data.toString().substring(0, resp.data.toString().length > 400 ? 400 : resp.data.toString().length) : resp.data}');
    } catch (_) {}
    final parsed = ApiResponseParser.extractList(resp);
    final categories = parsed.map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    categories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return categories;
  }

  Future<List<Map<String, dynamic>>> getLiveNews() async {
    final resp = await remote.fetchLive();
    _logEndpoint('Live news', resp);
    return ApiResponseParser.extractList(resp);
  }

  Future<List<Article>> getBlogs({
    int? limit,
    int? offset,
    String? category,
  }) async {
    final resp = await remote.fetchBlogs(
      limit: limit,
      offset: offset,
      category: category,
    );
    _logEndpoint('Blogs', resp);
    return ApiResponseParser.extractList(resp)
        .map((e) => Article.fromJson(e))
        .where((e) => e.title.isNotEmpty)
        .toList();
  }

  Future<Map<String, dynamic>?> getQuote() async {
    final resp = await remote.fetchQuote();
    _logEndpoint('Quote', resp);
    final map = ApiResponseParser.extractMap(resp);
    return map.isEmpty ? null : map;
  }

  Future<List<VideoItem>> getVideoPreviews({
    int pageSize = 10,
    String? scope,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    String? lang,
    String? cursor,
  }) async {
    final resp = await remote.fetchVideoFeed(
      pageSize: pageSize, scope: scope, state: state, district: district, city: city, subdistrict: subdistrict, village: village, lang: lang, cursor: cursor,
    );
    _logEndpoint('Video feed', resp);
    return ApiResponseParser.extractList(resp).map((e) => VideoItem.fromJson(e)).where((e) => e.url.isNotEmpty).toList();
  }

  Future<List<VideoItem>> getShortsPreviews({
    int pageSize = 10,
    String? scope,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    String? lang,
    String? cursor,
  }) async {
    final resp = await remote.fetchShortsFeed(
      pageSize: pageSize, scope: scope, state: state, district: district, city: city, subdistrict: subdistrict, village: village, lang: lang, cursor: cursor,
    );
    _logEndpoint('Shorts feed', resp);
    return ApiResponseParser.extractList(resp).map((e) => VideoItem.fromJson(e)).where((e) => e.url.isNotEmpty).toList();
  }

  Future<List<Epaper>> getEpapers({String? date, String? state, String? district, String? city, String? lang}) async {
    final resp = await remote.fetchEpapers(date: date, state: state, district: district, city: city, lang: lang);
    _logEndpoint('Epapers', resp);
    return ApiResponseParser.extractList(resp).map((e) => Epaper.fromJson(e)).where((e) => e.title.isNotEmpty).toList();
  }

  Future<List<Article>> getRecommendations({
    int? limit,
    String? lang,
    String? state,
    String? district,
    String? city,
    String? village,
    String? subdistrict,
    String? category,
  }) async {
    final resp = await remote.fetchRecommendations(
      limit: limit,
      lang: lang,
      state: state,
      district: district,
      city: city,
      village: village,
      subdistrict: subdistrict,
      category: category,
    );
    _logEndpoint('Recommendations', resp);
    return ApiResponseParser.extractList(resp).map((e) => Article.fromJson(e)).where((e) => e.title.isNotEmpty).toList();
  }

  Future<List<Map<String, dynamic>>> getCmsBlocks() async {
    final blocks = <Map<String, dynamic>>[];
    for (final slug in const ['announcements', 'about', 'terms', 'privacy']) {
      try {
        final resp = await remote.fetchCmsBlock(slug);
        _logEndpoint('CMS $slug', resp);
        final map = ApiResponseParser.extractMap(resp);
        if (map.isNotEmpty) blocks.add(map);
      } catch (e) {
        if (kDebugMode) debugPrint('CMS $slug load failed: $e');
      }
    }
    return blocks;
  }

  Future<List<Map<String, dynamic>>> getPosters({String? category, String? lang}) async {
    try {
      final resp = await remote.fetchPosters(category: category, lang: lang);
      _logEndpoint('Posters ${category ?? 'all'}', resp);
      return ApiResponseParser.extractList(resp);
    } catch (e) {
      if (kDebugMode) debugPrint('Posters load failed: $e');
      return [];
    }
  }

  Future<bool> getTtsAvailability() async {
    try {
      final resp = await remote.fetchTtsProbe();
      _logEndpoint('TTS stats', resp);
      return (resp.statusCode ?? 0) < 500;
    } catch (e) {
      if (kDebugMode) debugPrint('TTS availability failed: $e');
      return true;
    }
  }

  Future<PaginatedArticles?> getCachedFeed() async {
    final raw = await storage.read(_feedCacheKey);
    if (raw == null) return null;
    try {
      final Map<String, dynamic> body = json.decode(raw);
      return PaginatedArticles.fromJson(body);
    } catch (_) {
      return null;
    }
  }

  void _logEndpoint(String label, dynamic resp) {
    try {
      final list = ApiResponseParser.extractList(resp);
      debugPrint('[$label] URL=${resp.requestOptions.uri} STATUS=${resp.statusCode} PAYLOAD=${resp.data.runtimeType} PARSED_COUNT=${list.length}');
    } catch (_) {}
  }

  // Telemetry
  Future<void> trackImpression(String articleId) async {
    try { await remote.trackImpression(articleId, sessionId); } catch (_) {}
  }
  Future<void> trackClick(String articleId) async {
    try { await remote.trackClick(articleId, sessionId); } catch (_) {}
  }
  Future<void> trackDwell(String articleId, int seconds) async {
    try { await remote.trackDwell(articleId, seconds, sessionId); } catch (_) {}
  }

  // Reactions & Comments
  Future<void> reactToArticle(String slug, String action) async {
    await remote.reactToArticle(slug, action);
  }

  Future<List<Map<String, dynamic>>> fetchComments(String slug) async {
    final resp = await remote.fetchComments(slug);
    return ApiResponseParser.extractList(resp);
  }

  Future<void> postComment(String slug, String text) async {
    await remote.postComment(slug, text);
  }
}
