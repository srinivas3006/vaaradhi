import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class SearchRemoteDataSource {
  final ApiClient apiClient;

  SearchRemoteDataSource({required this.apiClient});

  Future<Response> search({
    required String q,
    int pageSize = 20,
    String? category,
    String? lang,
    String? cursor,
    CancelToken? cancelToken,
  }) async {
    final params = <String, dynamic>{'q': q, 'page_size': pageSize};
    if (category != null) params['category'] = category;
    if (lang != null) params['lang'] = lang;
    if (cursor != null) params['cursor'] = cursor;
    return apiClient.dio.get('search/', queryParameters: params, cancelToken: cancelToken);
  }

  Future<Response> fetchTrending() async {
    return apiClient.dio.get('search/trending/');
  }

  Future<Response> fetchZeroResults() async {
    return apiClient.dio.get('search/zero-results/');
  }
}
