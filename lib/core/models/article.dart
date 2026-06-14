class Article {
  final String id;
  final String title;
  final String summary;
  final String imageUrl;
  final String category;
  final String timeAgo;
  final String views;

  const Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.imageUrl,
    required this.category,
    required this.timeAgo,
    required this.views,
  });

  factory Article.fromMap(Map<String, String> map) {
    return Article(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      summary: map['summary'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      category: map['category'] ?? '',
      timeAgo: map['timeAgo'] ?? '',
      views: map['views'] ?? '',
    );
  }

  Map<String, String> toMap() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'imageUrl': imageUrl,
      'category': category,
      'timeAgo': timeAgo,
      'views': views,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Article && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
