import '../network/api_client.dart';
import '../models/article.dart';
import '../models/api_response.dart';

class ArticleRepository {
  final ApiClient apiClient;

  ArticleRepository({required this.apiClient});

  // Fetch article feed (paginated)
  Future<ApiResponse<List<Article>>> getFeed({
    String? cursor,
    int pageSize = 20,
    String? category,
    bool? breaking,
    String? state,
    String? district,
  }) async {
    final Map<String, dynamic> params = {
      'page_size': pageSize,
    };
    if (cursor != null) params['cursor'] = cursor;
    if (category != null) params['category'] = category;
    if (breaking != null) params['breaking'] = breaking;
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;

    final response = await apiClient.get('/articles/feed/', queryParameters: params);
    
    return ApiResponse<List<Article>>.fromJson(
      response.data,
      (data) => (data as List).map((e) => Article.fromJson(e)).toList(),
    );
  }

  // Fetch video/shorts feed
  Future<ApiResponse<List<Article>>> getShortsFeed({
    String? cursor,
    int pageSize = 20,
  }) async {
    final Map<String, dynamic> queryParams = {
      'cursor': ?cursor,
      'page_size': pageSize,
    };

    final response = await apiClient.get('/articles/shorts-feed/', queryParameters: queryParams);
    
    return ApiResponse<List<Article>>.fromJson(
      response.data,
      (data) => (data as List).map((e) => Article.fromJson(e)).toList(),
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

  // Get Bookmarks
  Future<ApiResponse<List<Article>>> getBookmarks({int page = 1}) async {
    final response = await apiClient.get('/bookmarks/', queryParameters: {'page': page});
    return ApiResponse<List<Article>>.fromJson(
      response.data,
      (data) => (data as List).map((e) => Article.fromJson(e['article'] ?? e)).toList(),
    );
  }

  // Toggle Bookmark
  Future<void> toggleBookmark(String slug) async {
    await apiClient.post('/bookmarks/toggle/', data: {'object_id': slug});
  }

  // Search articles
  Future<ApiResponse<List<Article>>> searchArticles(String query, {int page = 1}) async {
    final response = await apiClient.get(
      '/search/',
      queryParameters: {'q': query, 'page': page},
    );
    return ApiResponse<List<Article>>.fromJson(
      response.data,
      (data) {
        if (data is List) {
          return data.map((e) => Article.fromJson(e as Map<String, dynamic>)).toList();
        }
        if (data is Map && data['results'] != null) {
          return (data['results'] as List).map((e) => Article.fromJson(e as Map<String, dynamic>)).toList();
        }
        return [];
      }
    );
  }
}
