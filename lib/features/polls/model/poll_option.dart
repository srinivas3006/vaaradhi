class PollOption {
  final String id;
  final String text;
  final int votes;
  final double percentage;

  const PollOption({
    required this.id,
    required this.text,
    this.votes = 0,
    this.percentage = 0.0,
  });

  factory PollOption.fromJson(Map<String, dynamic> json) {
    return PollOption(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? json['label'] as String? ?? '',
      votes: json['votes'] as int? ?? json['vote_count'] as int? ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
