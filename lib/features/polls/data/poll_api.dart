import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';

class PollApi {
  final ApiClient apiClient;

  PollApi({required this.apiClient});

  Future<Response> fetchActivePolls() async {
    return apiClient.dio.get('polls/');
  }

  Future<Response> vote({required String pollId, required String optionId}) async {
    return apiClient.dio.post(
      '/polls/$pollId/vote/',
      data: {'option_id': optionId},
    );
  }
}
