import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class HomeRemoteDataSource {
  final ApiClient apiClient;
  HomeRemoteDataSource({required this.apiClient});

  Future<Response> fetchFeed({
    int pageSize = 20,
    String? category,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    String? lang,
    double? latitude,
    double? longitude,
    String? scope,
    String? cursor,
    bool? breaking,
  }) async {
    if (cursor != null && cursor.startsWith('http')) return apiClient.dio.get(cursor);

    final Map<String, dynamic> params = {'page_size': pageSize};

    if (cursor != null && cursor.isNotEmpty) {
      params['cursor'] = cursor;
    }
    if (lang != null && lang.isNotEmpty) {
      params['lang'] = lang;
    }

    // 1. Category News: GET /api/v1/articles/feed/?category=<slug>&page_size=20
    if (category != null && category.isNotEmpty) {
      params['category'] = category;
    }

    // 2. Breaking News: GET /api/v1/articles/feed/?breaking=true&page_size=20
    if (breaking == true) {
      params['breaking'] = true;
    }

    // 3. Local News (scope=local): Follow Section 9.2 location priority rules
    if (scope == 'local') {
      params['scope'] = 'local';
      
      bool hasVal(String? s) => s != null && s.trim().isNotEmpty;

      if (hasVal(state)) params['state'] = state!.trim();
      if (hasVal(district)) params['district'] = district!.trim();

      // Priority 1: village + subdistrict
      if (hasVal(village)) {
        if (hasVal(subdistrict)) params['subdistrict'] = subdistrict!.trim();
        params['village'] = village!.trim();
      }
      // Priority 2: subdistrict (no village)
      else if (hasVal(subdistrict)) {
        params['subdistrict'] = subdistrict!.trim();
      }
      // Priority 3: city (no subdistrict, no village)
      else if (hasVal(city)) {
        params['city'] = city!.trim();
      }
      // Priority 4: district & state only (already set above)
    } else if (scope == 'main') {
      // Only attach scope=main when explicitly needed or in main feed without category/breaking
      if (category == null && breaking != true) {
        params['scope'] = 'main';
      }
    }

    if (latitude != null && longitude != null) {
      params['latitude'] = latitude;
      params['longitude'] = longitude;
    }

    return apiClient.dio.get('articles/feed/', queryParameters: params);
  }

  Future<Response> fetchArticleDetail(String slug) async {
    return apiClient.dio.get('articles/$slug/');
  }

  Future<Response> fetchFeatured({
    String? state, 
    String? district, 
    String? city, 
    String? subdistrict, 
    String? village,
    String? lang,
    double? latitude, 
    double? longitude,
  }) async {
    final params = <String, dynamic>{};
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    if (subdistrict != null) params['subdistrict'] = subdistrict;
    if (village != null) params['village'] = village;
    if (lang != null) params['lang'] = lang;
    if (latitude != null && longitude != null) {
      params['latitude'] = latitude;
      params['longitude'] = longitude;
    }
    return apiClient.dio.get('articles/featured/', queryParameters: params);
  }

  Future<Response> fetchCategories() async {
    return apiClient.dio.get('categories/');
  }

  Future<Response> fetchLive() async => apiClient.dio.get('articles/live/');
  
  Future<Response> fetchBlogs({
    int? limit,
    int? offset,
    String? category,
  }) async {
    final params = <String, dynamic>{};
    if (limit != null) params['limit'] = limit;
    if (offset != null) params['offset'] = offset;
    if (category != null) params['category'] = category;
    return apiClient.dio.get('articles/blogs/', queryParameters: params);
  }
  Future<Response> fetchQuote() async => apiClient.dio.get('quotes/random/');
  
  Future<Response> fetchVideoFeed({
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
    if (cursor != null && cursor.startsWith('http')) return apiClient.dio.get(cursor);

    final Map<String, dynamic> params = {'page_size': pageSize};
    params['scope'] = scope ?? 'main';
    if (cursor != null) params['cursor'] = cursor;
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    if (subdistrict != null) params['subdistrict'] = subdistrict;
    if (village != null) params['village'] = village;
    if (lang != null) params['lang'] = lang;
    return apiClient.dio.get('articles/video-feed/', queryParameters: params);
  }

  Future<Response> fetchShortsFeed({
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
    if (cursor != null && cursor.startsWith('http')) return apiClient.dio.get(cursor);

    final Map<String, dynamic> params = {'page_size': pageSize};
    params['scope'] = scope ?? 'main';
    if (cursor != null) params['cursor'] = cursor;
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    if (subdistrict != null) params['subdistrict'] = subdistrict;
    if (village != null) params['village'] = village;
    if (lang != null) params['lang'] = lang;
    return apiClient.dio.get('articles/shorts-feed/', queryParameters: params);
  }
  Future<Response> fetchEpapers({String? date, String? state, String? district, String? city, String? lang}) async {
    final Map<String, dynamic> params = {};
    if (date != null) params['date'] = date;
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    if (lang != null) params['lang'] = lang;
    return apiClient.dio.get('articles/epapers/', queryParameters: params);
  }
  Future<Response> fetchRecommendations({
    int? limit,
    String? lang,
    String? state,
    String? district,
    String? city,
    String? village,
    String? subdistrict,
    String? category,
  }) async {
    final params = <String, dynamic>{};
    if (limit != null) params['limit'] = limit;
    if (lang != null) params['lang'] = lang;
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    if (village != null) params['village'] = village;
    if (subdistrict != null) params['subdistrict'] = subdistrict;
    if (category != null) params['category'] = category;
    return apiClient.dio.get('articles/recommendations/', queryParameters: params);
  }
  Future<Response> fetchCmsBlock(String slug) async => apiClient.dio.get('cms/$slug/');
  Future<Response> fetchTtsProbe() async => apiClient.dio.get('articles/tts/stats/');

  Future<Response> generateTts({
    required String content,
    required String language,
    required String objectId,
    String objectType = 'article',
  }) async {
    return apiClient.dio.post('articles/tts/', data: {
      'content': content,
      'language': language,
      'object_type': objectType,
      'object_id': objectId,
    });
  }

  Future<Response> fetchTtsStatus(String taskId) async {
    return apiClient.dio.get('articles/tts/status/$taskId/');
  }

  Future<Response> fetchPosters({String? category, String? lang, int pageSize = 10}) async {
    final params = <String, dynamic>{'page_size': pageSize};
    if (category != null) params['category'] = category;
    if (lang != null) params['lang'] = lang;
    return apiClient.dio.get('posters/', queryParameters: params);
  }

  Future<Response> trackImpression(String articleId, String sessionId) async {
    return apiClient.dio.post('articles/recommendation/impression/', data: {'article_id': articleId, 'session_id': sessionId});
  }
  Future<Response> trackClick(String articleId, String sessionId) async {
    return apiClient.dio.post('articles/recommendation/click/', data: {'article_id': articleId, 'session_id': sessionId});
  }
  Future<Response> trackDwell(String articleId, int seconds, String sessionId) async {
    return apiClient.dio.post('articles/recommendation/dwell/', data: {'article_id': articleId, 'seconds': seconds, 'session_id': sessionId});
  }

  Future<Response> fetchComments(String slug) async {
    return apiClient.dio.get('articles/$slug/comments/');
  }

  Future<Response> postComment(String slug, String text) async {
    return apiClient.dio.post('articles/$slug/comments/', data: {'text': text});
  }

  Future<Response> reactToArticle(String slug, String action) async {
    return apiClient.dio.post('articles/$slug/react/', data: {'action': action});
  }
}
