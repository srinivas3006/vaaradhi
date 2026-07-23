import 'poll_option.dart';

class Poll {
  final String id;
  final String question;
  final bool isActive;
  final bool isExpired;
  final List<PollOption> options;
  final int totalVotes;
  final String? userVoteOptionId;
  final DateTime? startTime;
  final DateTime? endTime;

  const Poll({
    required this.id,
    required this.question,
    required this.isActive,
    required this.isExpired,
    required this.options,
    required this.totalVotes,
    this.userVoteOptionId,
    this.startTime,
    this.endTime,
  });

  bool get hasVoted => userVoteOptionId != null && userVoteOptionId!.isNotEmpty;

  factory Poll.fromJson(Map<String, dynamic> json) {
    var list = json['options'] as List?;
    List<PollOption> parsedOptions = [];
    if (list != null && list.isNotEmpty) {
      parsedOptions = list.map((e) => PollOption.fromJson(e as Map<String, dynamic>)).toList();
    } else if (json.containsKey('option_a') || json.containsKey('option_b')) {
      if (json['option_a'] != null && json['option_a'].toString().isNotEmpty) {
        parsedOptions.add(PollOption(id: 'a', text: json['option_a'].toString(), votes: json['vote_a_count'] as int? ?? 0));
      }
      if (json['option_b'] != null && json['option_b'].toString().isNotEmpty) {
        parsedOptions.add(PollOption(id: 'b', text: json['option_b'].toString(), votes: json['vote_b_count'] as int? ?? 0));
      }
    }

    final userVote = json['user_vote']?.toString() ?? json['user_vote_option_id']?.toString();

    return Poll(
      id: json['id'] as String? ?? '',
      question: json['question'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? false,
      isExpired: json['is_expired'] as bool? ?? false,
      options: parsedOptions,
      totalVotes: json['total_votes'] as int? ?? 0,
      userVoteOptionId: userVote,
      startTime: json['start_time'] != null ? DateTime.tryParse(json['start_time'].toString()) : null,
      endTime: json['end_time'] != null ? DateTime.tryParse(json['end_time'].toString()) : null,
    );
  }
}
