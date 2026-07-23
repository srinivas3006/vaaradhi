import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

class UGCRemoteDataSource {
  final ApiClient apiClient;

  UGCRemoteDataSource({required this.apiClient});

  Future<Response> sendOtp({required String phone}) {
    return apiClient.dio.post('ugc/send-otp/', data: {'mobile': phone});
  }

  Future<Response> verifyOtp({required String phone, required String otp}) {
    return apiClient.dio.post('ugc/verify-otp/', data: {'mobile': phone, 'otp': otp});
  }

  Future<Response> submit(Map<String, dynamic> payload) {
    return apiClient.dio.post('ugc/submit/', data: payload);
  }

  Future<Response> uploadMedia({
    required String submissionId,
    required String mobile,
    required String mediaType,
    required String filePath,
    ProgressCallback? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'submission_id': submissionId,
      'mobile': mobile,
      'media_type': mediaType,
      'file': await MultipartFile.fromFile(filePath),
    });
    return apiClient.dio.post('ugc/upload-media/', data: formData, onSendProgress: onSendProgress);
  }

  Future<Response> fetchFeed({
    String? cursor,
    String? scope,
    String? state,
    String? district,
    String? city,
    String? subdistrict,
    String? village,
    int? pageSize,
  }) {
    if (cursor != null && cursor.startsWith('http')) return apiClient.dio.get(cursor);

    final Map<String, dynamic> params = {};
    params['scope'] = scope ?? 'main';
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    if (city != null) params['city'] = city;
    if (subdistrict != null) params['subdistrict'] = subdistrict;
    if (village != null) params['village'] = village;
    if (pageSize != null) params['page_size'] = pageSize;
    return apiClient.dio.get(
      '/ugc/feed/',
      queryParameters: params,
    );
  }

  Future<Response> report({required String ugcId, required String reason}) {
    return apiClient.dio.post('ugc/report/', data: {'submission_id': ugcId, 'reason': reason});
  }

  Future<Response> fetchReporterDashboard() {
    return apiClient.dio.get('ugc/reporter/dashboard/');
  }

  Future<Response> fetchReporterSubmissions({String? cursor, int? pageSize}) {
    if (cursor != null && cursor.startsWith('http')) return apiClient.dio.get(cursor);

    final params = <String, dynamic>{};
    if (pageSize != null) params['page_size'] = pageSize;
    return apiClient.dio.get('ugc/reporter/submissions/', queryParameters: params);
  }
}
