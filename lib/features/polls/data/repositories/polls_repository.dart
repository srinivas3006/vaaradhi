import 'package:varadhi/core/network/api_client.dart';
import 'package:varadhi/features/polls/data/models/poll_model.dart';

class PollsRepository {
  final ApiClient apiClient;

  PollsRepository({required this.apiClient});

  Future<List<Poll>> getPolls() async {
    final response = await apiClient.get('/polls/');
    if (response.data is List) {
      return (response.data as List).map((e) => Poll.fromJson(Map<String, dynamic>.from(e))).toList();
    } else if (response.data is Map && response.data['results'] != null) {
      return (response.data['results'] as List).map((e) => Poll.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  Future<Poll> vote(String pollId, String optionId) async {
    final response = await apiClient.post('/polls/$pollId/vote/', data: {'option_id': optionId});
    return Poll.fromJson(Map<String, dynamic>.from(response.data));
  }
}
