class Article {
  final String id;
  final String title;
  final String slug;
  final String summary;
  final String content;
  final String imageUrl; // From thumbnail_url
  final String category; // Pulled from nested category object
  final String authorName;
  final String sourceName;
  final String language;
  final bool isFeatured;
  final bool isBreaking;
  final bool isBookmarked;
  final String? shareUrl;
  final int readTimeMinutes;
  final String views; // formatted view_count
  final String timeAgo; // Custom formatted from published_at
  final String? publishedAt;
  final String state;
  final String district;
  final String village;
  final String subdistrict;
  final String? ttsUrl; // Specific to detail or recommendations
  
  // Specific to Video/Shorts/Live if we reuse this model, or we can make specific models
  final String? youtubeVideoId;
  final String? youtubeUrl;
  final bool? isLive;
  final bool? isShort;

  const Article({
    required this.id,
    required this.title,
    this.slug = '',
    required this.summary,
    this.content = '',
    required this.imageUrl,
    required this.category,
    this.authorName = '',
    this.sourceName = '',
    this.language = 'te',
    this.isFeatured = false,
    this.isBreaking = false,
    this.isBookmarked = false,
    this.shareUrl,
    this.readTimeMinutes = 0,
    required this.views,
    required this.timeAgo,
    this.publishedAt,
    this.state = '',
    this.district = '',
    this.village = '',
    this.subdistrict = '',
    this.ttsUrl,
    this.youtubeVideoId,
    this.youtubeUrl,
    this.isLive,
    this.isShort,
  });

  factory Article.fromJson(Map<String, dynamic> map) {
    // Determine category name
    String categoryName = '';
    if (map['category'] is Map) {
      categoryName = map['category']['name'] ?? '';
    } else if (map['category'] is String) {
      categoryName = map['category'];
    }

    // Format views
    int viewCount = map['view_count'] ?? map['views_count'] ?? 0;
    String formattedViews = viewCount > 999 
        ? '${(viewCount / 1000).toStringAsFixed(1)}k' 
        : viewCount.toString();

    // Naive timeAgo logic for now (can use intl or timeago package later)
    String published = map['published_at'] ?? '';
    String timeAgoStr = '';
    if (published.isNotEmpty) {
      try {
        final date = DateTime.parse(published);
        final diff = DateTime.now().difference(date);
        if (diff.inDays > 0) {
          timeAgoStr = '${diff.inDays}d ago';
        } else if (diff.inHours > 0) {
          timeAgoStr = '${diff.inHours}h ago';
        } else if (diff.inMinutes > 0) {
          timeAgoStr = '${diff.inMinutes}m ago';
        } else {
          timeAgoStr = 'Just now';
        }
      } catch (e) {
        timeAgoStr = 'Recently';
      }
    }

    return Article(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      slug: map['slug'] ?? '',
      summary: map['summary'] ?? map['description'] ?? '',
      content: map['content'] ?? '',
      imageUrl: map['thumbnail_url'] ?? map['image_url'] ?? '',
      category: categoryName,
      authorName: map['author_name'] ?? map['channel_name'] ?? '',
      sourceName: map['source_name'] ?? '',
      language: map['language'] ?? 'te',
      isFeatured: map['is_featured'] ?? false,
      isBreaking: map['is_breaking'] ?? false,
      isBookmarked: map['is_bookmarked'] ?? false,
      shareUrl: map['share_url'],
      readTimeMinutes: map['read_time_minutes'] ?? 0,
      views: formattedViews,
      timeAgo: timeAgoStr,
      publishedAt: published,
      state: map['state'] ?? '',
      district: map['district'] ?? '',
      village: map['village'] ?? '',
      subdistrict: map['subdistrict'] ?? '',
      ttsUrl: map['tts_url'],
      youtubeVideoId: map['youtube_video_id'],
      youtubeUrl: map['youtube_url'],
      isLive: map['is_live'],
      isShort: map['is_short'],
    );
  }

  // Fallback for old toMap
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'thumbnail_url': imageUrl,
      'category': category,
      'views': views,
      'timeAgo': timeAgo,
    };
  }

  // Backward compatibility with existing fromMap
  factory Article.fromMap(Map<String, dynamic> map) {
    return Article.fromJson(map);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Article && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
