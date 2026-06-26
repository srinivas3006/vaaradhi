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
    String? lang,
    String? category,
    bool? breaking,
    String? state,
    String? district,
  }) async {
    // MOCK DATA FOR TESTING TO PREVENT DIO EXCEPTION
    await Future.delayed(const Duration(milliseconds: 500));
    
    final dummyArticles = List.generate(5, (index) {
      return Article(
        id: 'mock_article_$index',
        title: 'ట్రంప్ ఒక్కడు పోతే అంత సెట్... (Trump goes, everything sets)',
        summary: 'This is a mocked news article for testing the Top News Feed screen. '
                 'ఈ వార్త కేవలం టెస్టింగ్ కోసం మాత్రమే సృష్టించబడింది. (This news is created only for testing.) '
                 'यह समाचार केवल परीक्षण के लिए बनाया गया है।',
        content: 'Full content of the mock article...',
        imageUrl: 'https://picsum.photos/seed/$index/600/800',
        category: category ?? 'General',
        publishedAt: DateTime.now().toIso8601String(),
        isBreaking: breaking ?? false,
        views: '100',
        timeAgo: 'Just now',
      );
    });

    return ApiResponse<List<Article>>(
      data: dummyArticles,
      meta: null,
    );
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
