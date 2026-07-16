class VideoItem {
  final String id;
  final String title;
  final String channel;
  final String thumbnailUrl;
  final String views;
  final String duration;
  final int likes;
  bool isLiked;

  VideoItem({
    required this.id,
    required this.title,
    required this.channel,
    required this.thumbnailUrl,
    required this.views,
    required this.duration,
    required this.likes,
    this.isLiked = false,
  });
}
