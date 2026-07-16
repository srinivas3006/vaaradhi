import 'package:flutter/material.dart';
import '../data/mock_videos.dart';
import '../models/video_item.dart';

class VideoTab extends StatefulWidget {
  const VideoTab({super.key});

  @override
  State<VideoTab> createState() => _VideoTabState();
}

class _VideoTabState extends State<VideoTab> {
  late List<VideoItem> _videos;
  bool _isPlayingOverlay = true;

  @override
  void initState() {
    super.initState();
    _videos = List.of(mockVideos);
  }

  void _toggleLike(VideoItem video) {
    setState(() => video.isLiked = !video.isLiked);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        child: PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: _videos.length,
          itemBuilder: (context, index) {
            final video = _videos[index];
            return _VideoCard(
              video: video,
              onLike: () => _toggleLike(video),
            );
          },
        ),
      ),
    );
  }
}

class _VideoCard extends StatefulWidget {
  final VideoItem video;
  final VoidCallback onLike;

  const _VideoCard({required this.video, required this.onLike});

  @override
  State<_VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<_VideoCard> {
  bool _showPlayIcon = false;

  void _handleTap() {
    setState(() => _showPlayIcon = true);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _showPlayIcon = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    return GestureDetector(
      onTap: _handleTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(video.thumbnailUrl, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.15),
                  Colors.transparent,
                  Colors.black.withOpacity(0.75),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: _showPlayIcon ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Center(
              child: Icon(Icons.play_arrow_rounded,
                  color: Colors.white70, size: 72),
            ),
          ),
          // Right action rail
          Positioned(
            right: 12,
            bottom: 110,
            child: Column(
              children: [
                _railButton(
                  icon: video.isLiked
                      ? Icons.favorite
                      : Icons.favorite_border,
                  label: _formatCount(video.likes + (video.isLiked ? 1 : 0)),
                  color: video.isLiked ? const Color(0xFFE8412B) : Colors.white,
                  onTap: widget.onLike,
                ),
                const SizedBox(height: 18),
                _railButton(
                  icon: Icons.mode_comment_outlined,
                  label: 'Chat',
                  color: Colors.white,
                  onTap: () {},
                ),
                const SizedBox(height: 18),
                _railButton(
                  icon: Icons.share_outlined,
                  label: 'Share',
                  color: Colors.white,
                  onTap: () {},
                ),
              ],
            ),
          ),
          // Bottom title/meta
          Positioned(
            left: 16,
            right: 90,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.channel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${video.views} · ${video.duration}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _railButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 11)),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}
