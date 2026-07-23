import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../../../core/network/response_parser.dart';
import '../model/poll.dart';
import 'poll_api.dart';

class PollRepository {
  final PollApi api;

  PollRepository({required this.api});

  Future<List<Poll>> getPolls() async {
    try {
      final resp = await api.fetchActivePolls();
      final parsed = ApiResponseParser.extractList(resp);
      return parsed.map((e) => Poll.fromJson(e)).toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Polls load failed: $e');
      return [];
    }
  }

  Future<Poll> vote({required String pollId, required String optionId}) async {
    try {
      final resp = await api.vote(pollId: pollId, optionId: optionId);
      final map = ApiResponseParser.extractMap(resp);
      return Poll.fromJson(map);
    } on DioException catch (e) {
      if (e.response?.data is Map) {
        final data = e.response!.data as Map;
        String? msg;
        if (data.containsKey('errors') && data['errors'] is Map) {
          msg = data['errors']['message']?.toString();
        } else if (data.containsKey('message')) {
          msg = data['message']?.toString();
        }
        if (msg != null && msg.toLowerCase().contains('already voted')) {
          final polls = await getPolls();
          if (polls.isNotEmpty) {
            return polls.firstWhere((p) => p.id == pollId, orElse: () => polls.first);
          }
        }
      }
      rethrow;
    }
  }
}
