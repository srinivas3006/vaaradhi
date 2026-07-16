class UgcSubmission {
  final String id;
  final String title;
  final String description;
  final String type; // 'image', 'video', 'text'
  final String mediaUrl;
  final String thumbnailUrl;
  final String submitterName;
  final String status;
  final String createdAt;

  UgcSubmission({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.mediaUrl,
    required this.thumbnailUrl,
    required this.submitterName,
    required this.status,
    required this.createdAt,
  });

  factory UgcSubmission.fromJson(Map<String, dynamic> json) {
    String submitter = 'Unknown';
    if (json['submitted_by'] != null && json['submitted_by'] is Map) {
      submitter = json['submitted_by']['name'] ?? json['submitted_by']['full_name'] ?? 'Unknown';
    }

    return UgcSubmission(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? 'image',
      mediaUrl: json['media_url'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
      submitterName: submitter,
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] ?? '',
    );
  }
}
