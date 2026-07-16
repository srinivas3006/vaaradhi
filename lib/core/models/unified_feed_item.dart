import 'article.dart';

enum FeedItemType { article, video, ad, ugc, unknown }

class UnifiedFeedItem {
  final String id;
  final FeedItemType type;
  
  // If it's an article/video/ugc, it might be parseable into an Article model
  final Article? articleData;
  
  // If it's an ad, it might have specific ad fields (parsed from metadata or top level)
  final Map<String, dynamic>? rawData;

  UnifiedFeedItem({
    required this.id,
    required this.type,
    this.articleData,
    this.rawData,
  });

  factory UnifiedFeedItem.fromJson(Map<String, dynamic> json) {
    final String typeStr = json['type'] ?? 'article';
    FeedItemType type = FeedItemType.unknown;
    
    switch (typeStr) {
      case 'article':
        type = FeedItemType.article;
        break;
      case 'video':
        type = FeedItemType.video;
        break;
      case 'ad':
        type = FeedItemType.ad;
        break;
      case 'ugc':
        type = FeedItemType.ugc;
        break;
      default:
        type = FeedItemType.unknown;
    }

    Article? article;
    if (type == FeedItemType.article || type == FeedItemType.video || type == FeedItemType.ugc) {
      // Pass the entire json to Article since the API usually spreads article fields at the top level
      article = Article.fromJson(json);
    }

    return UnifiedFeedItem(
      id: json['id'] ?? '',
      type: type,
      articleData: article,
      rawData: json,
    );
  }
}
