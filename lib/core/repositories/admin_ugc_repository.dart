import 'package:varadhi/core/network/api_client.dart';
import 'package:varadhi/core/models/api_response.dart';
import 'package:varadhi/core/models/ugc_submission.dart';

class AdminUgcRepository {
  final ApiClient apiClient;

  AdminUgcRepository({required this.apiClient});

  Future<ApiResponse<List<UgcSubmission>>> getModerationQueue({int page = 1}) async {
    final response = await apiClient.get(
      '/admin/ugc/queue/', // or '/api/v1/ugc/moderation/queue/' based on API
      queryParameters: {'page': page, 'page_size': 20},
    );
    
    return ApiResponse<List<UgcSubmission>>.fromJson(
      response.data,
      (data) => (data as List).map((e) => UgcSubmission.fromJson(e)).toList(),
    );
  }

  Future<void> approveSubmission(String submissionId) async {
    await apiClient.post('/admin/ugc/submissions/$submissionId/approve/');
  }

  Future<void> rejectSubmission(String submissionId, {String? reason}) async {
    await apiClient.post(
      '/admin/ugc/submissions/$submissionId/reject/',
      data: {'reason': reason ?? 'Violates guidelines'},
    );
  }
}
