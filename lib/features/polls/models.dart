import 'package:flutter/foundation.dart';

class PollOption {
  final String id;
  final String text;
  final int votes;
  final double percentage;

  PollOption({
    required this.id,
    required this.text,
    required this.votes,
    this.percentage = 0.0,
  });

  factory PollOption.fromJson(Map<String, dynamic> json) {
    final map = json;
    try {
      final voteCount = map['vote_count'] != null
          ? int.tryParse(map['vote_count'].toString()) ?? 0
          : (map['votes'] != null ? int.tryParse(map['votes'].toString()) ?? 0 : 0);
      final pct = map['percentage'] != null
          ? double.tryParse(map['percentage'].toString()) ?? 0.0
          : 0.0;
      return PollOption(
        id: map['id']?.toString() ?? '',
        text: map['text']?.toString() ?? map['label']?.toString() ?? '',
        votes: voteCount,
        percentage: pct,
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[PollOption.fromJson] parse error: $e');
        debugPrint(st.toString());
        debugPrint('payload: ${map.toString()}');
      }
      return PollOption(id: '', text: '', votes: 0);
    }
  }
}

class Poll {
  final String id;
  final String question;
  final List<PollOption> options;
  final bool isExpired;
  final String? userVotedOptionId;
  final int totalVotes;

  Poll({
    required this.id,
    required this.question,
    required this.options,
    this.isExpired = false,
    this.userVotedOptionId,
    this.totalVotes = 0,
  });

  bool get hasVoted => userVotedOptionId != null && userVotedOptionId!.isNotEmpty;

  factory Poll.fromJson(Map<String, dynamic> json) {
    final map = json;
    final rawOpts = map['options'] ?? map['choices'] ?? <dynamic>[];
    final List<PollOption> opts = [];

    if (rawOpts is List && rawOpts.isNotEmpty) {
      for (final e in List<dynamic>.from(rawOpts)) {
        try {
          if (e is Map) {
            opts.add(PollOption.fromJson(Map<String, dynamic>.from(e)));
          } else if (e is String) {
            opts.add(PollOption(id: e, text: e, votes: 0));
          }
        } catch (_) {}
      }
    } else if (map.containsKey('option_a') || map.containsKey('option_b')) {
      if (map['option_a'] != null && map['option_a'].toString().isNotEmpty) {
        opts.add(PollOption(id: 'a', text: map['option_a'].toString(), votes: map['vote_a_count'] as int? ?? 0));
      }
      if (map['option_b'] != null && map['option_b'].toString().isNotEmpty) {
        opts.add(PollOption(id: 'b', text: map['option_b'].toString(), votes: map['vote_b_count'] as int? ?? 0));
      }
    }

    final userVote = map['user_vote']?.toString() ?? map['user_vote_option_id']?.toString();

    try {
      return Poll(
        id: map['id']?.toString() ?? '',
        question: map['question']?.toString() ?? map['title']?.toString() ?? '',
        options: opts,
        isExpired: map['expired'] == true || map['is_expired'] == true,
        userVotedOptionId: userVote,
        totalVotes: map['total_votes'] != null ? int.tryParse(map['total_votes'].toString()) ?? 0 : 0,
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[Poll.fromJson] parse error: $e');
        debugPrint(st.toString());
        debugPrint('payload: ${map.toString()}');
      }
      return Poll(id: '', question: '', options: []);
    }
  }

  Poll copyWithIncrement(String optionId) {
    final newOptions = options.map((o) {
      if (o.id == optionId) return PollOption(id: o.id, text: o.text, votes: o.votes + 1);
      return o;
    }).toList();
    return Poll(id: id, question: question, options: newOptions, isExpired: isExpired, userVotedOptionId: optionId);
  }

  Poll copyWith({List<PollOption>? options, bool? isExpired, String? userVotedOptionId, int? totalVotes}) {
    return Poll(
      id: id,
      question: question,
      options: options ?? this.options,
      isExpired: isExpired ?? this.isExpired,
      userVotedOptionId: userVotedOptionId ?? this.userVotedOptionId,
      totalVotes: totalVotes ?? this.totalVotes,
    );
  }
}
