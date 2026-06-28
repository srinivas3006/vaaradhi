import 'package:dio/dio.dart';
import '../../domain/repositories/home_repository.dart';
import '../models/category_model.dart';
import '../models/paginated_articles_response.dart';
import '../models/article_detail_model.dart';

class HomeRepositoryImpl implements HomeRepository {
  final Dio _dio;

  HomeRepositoryImpl(this._dio);

  @override
  Future<PaginatedArticlesResponse> fetchFeed({
    int page = 1,
    int pageSize = 20,
    String? categoryId,
    String? language,
    String? district,
    String? state,
    String? city,
  }) async {
    final Map<String, dynamic> params = {'page': page, 'page_size': pageSize};
    if (categoryId != null) params['category'] = categoryId;
    if (language != null) params['lang'] = language;
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    

    final response = await _dio.get('/articles/feed/', queryParameters: params);
    return PaginatedArticlesResponse.fromJson(response.data);
  }

  @override
  Future<PaginatedArticlesResponse> fetchFeatured({
    String? state,
    String? district,
    String? city,
  }) async {
    final Map<String, dynamic> params = {};
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    final response = await _dio.get('/articles/featured/', queryParameters: params);
    return PaginatedArticlesResponse.fromJson(response.data);
  }

  @override
  Future<PaginatedArticlesResponse> fetchLive() async {
    final response = await _dio.get('/articles/live/');
    return PaginatedArticlesResponse.fromJson(response.data);
  }

  @override
  Future<List<CategoryModel>> fetchCategories() async {
    final response = await _dio.get('/categories/');
    final data = response.data;
    final List<dynamic> list = data is List ? data : (data['data'] ?? data['results'] ?? []);
    return list.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<ArticleDetailModel> fetchArticleDetail(String slug) async {
    final response = await _dio.get('/articles/$slug/');
    return ArticleDetailModel.fromJson(response.data['data'] ?? response.data);
  }
}
