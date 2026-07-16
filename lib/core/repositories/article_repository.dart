import '../network/api_client.dart';
import '../models/article.dart';
import '../models/unified_feed_item.dart';
import '../models/api_response.dart';

class ArticleRepository {
  final ApiClient apiClient;

  ArticleRepository({required this.apiClient});

  // Fetch unified feed (paginated)
  Future<ApiResponse<List<UnifiedFeedItem>>> getFeed({
    String? cursor,
    int pageSize = 20,
    String? lang,
    String? category,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
  }) async {
    final Map<String, dynamic> queryParams = {
      if (cursor != null) 'cursor': cursor,
      'page_size': pageSize,
      if (lang != null) 'lang': lang,
      if (category != null) 'category': category,
      if (state != null) 'state': state,
      if (district != null) 'district': district,
      if (city != null) 'city': city,
      if (subdistrict != null) 'subdistrict': subdistrict,
      if (village != null) 'village': village,
    };

    final response = await apiClient.get('/feed/', queryParameters: queryParams);
    
    return ApiResponse<List<UnifiedFeedItem>>.fromJson(
      response.data,
      (data) => (data as List).map((e) => UnifiedFeedItem.fromJson(e)).toList(),
    );
  }

  // Recommendation Tracking
  Future<void> recordImpression(String articleId) async {
    try {
      await apiClient.post('/articles/recommendation/impression/', data: {
        'article_id': articleId,
        'session_id': 'guest-session-123' // Replace with proper session if available
      });
    } catch (_) {}
  }

  Future<void> recordDwell(String articleId, int seconds) async {
    try {
      await apiClient.post('/articles/recommendation/dwell/', data: {
        'article_id': articleId,
        'seconds': seconds,
        'session_id': 'guest-session-123'
      });
    } catch (_) {}
  }

  // Fetch video/shorts feed
  Future<ApiResponse<List<Article>>> getShortsFeed({
    String? cursor,
    int pageSize = 20,
    String? lang,
  }) async {
    final Map<String, dynamic> queryParams = {
      'cursor': ?cursor,
      'page_size': pageSize,
      'lang': ?lang,
    };

    final response = await apiClient.get('/articles/shorts-feed/', queryParameters: queryParams);
    
    return ApiResponse<List<Article>>.fromJson(
      response.data,
      (data) => (data as List).map((e) => Article.fromJson(e)).toList(),
    );
  }

  // Fetch epapers
  Future<ApiResponse<List<String>>> getEpapers({String lang = 'te'}) async {
    final response = await apiClient.get('/articles/epapers/', queryParameters: {'lang': lang});
    // Assuming data returns a list of objects containing a pdf_url or image_url.
    // For now returning list of dummy URLs or parsed from real if known
    return ApiResponse<List<String>>.fromJson(
      response.data,
      (data) => (data as List).map((e) => e['pdf_url'] as String? ?? e['image_url'] as String? ?? '').toList(),
    );
  }

  // Fetch article details
  Future<ApiResponse<Article>> getArticleDetail(String slug) async {
    final response = await apiClient.get('/articles/$slug/');
    return ApiResponse<Article>.fromJson(
      response.data,
      (json) => Article.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> getEpaper({String? date, String? edition}) async {
    final queryParams = <String, dynamic>{};
    if (date != null) queryParams['date'] = date;
    if (edition != null) queryParams['edition'] = edition;
    
    final response = await apiClient.get(
      '/epaper/',
      queryParameters: queryParams,
    );
    return ApiResponse<Map<String, dynamic>>.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
  }
}
