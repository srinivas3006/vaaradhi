import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class VideoRemoteDataSource {
  final ApiClient apiClient;
  VideoRemoteDataSource({required this.apiClient});

  Future<Response> fetchVideoFeed({
    int page = 1,
    int pageSize = 20,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    String? lang,
    double? lat,
    double? lng,
    String? scope,
  }) async {
    final Map<String, dynamic> params = {'page': page, 'page_size': pageSize};
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    if (subdistrict != null) params['subdistrict'] = subdistrict;
    if (village != null) params['village'] = village;
    if (lang != null) params['lang'] = lang;
    if (scope != null) params['scope'] = scope;
    if (lat != null && lng != null) {
      params['lat'] = lat;
      params['lng'] = lng;
    }
    return apiClient.dio.get('articles/video-feed/', queryParameters: params);
  }

  Future<Response> fetchShortsFeed({
    int page = 1,
    int pageSize = 20,
    String? cursor,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    String? lang,
    double? lat,
    double? lng,
    String? scope,
  }) async {
    if (cursor != null && cursor.startsWith('http')) return apiClient.dio.get(cursor);

    final Map<String, dynamic> params = {'page_size': pageSize};
    params['page'] = page;
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    if (subdistrict != null) params['subdistrict'] = subdistrict;
    if (village != null) params['village'] = village;
    if (lang != null) params['lang'] = lang;
    params['scope'] = scope ?? 'main';
    if (lat != null && lng != null) {
      params['lat'] = lat;
      params['lng'] = lng;
    }
    return apiClient.dio.get('articles/shorts-feed/', queryParameters: params);
  }
}
