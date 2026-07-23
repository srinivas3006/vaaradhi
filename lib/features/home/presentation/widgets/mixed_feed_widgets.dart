import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/widgets/custom_network_image.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../ads/data/models/ad_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/providers/ads_providers.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:video_player/video_player.dart';
import 'package:varadhi/features/home/data/models.dart' as core_model;
import 'package:varadhi/providers/home_providers.dart';
import 'package:varadhi/features/home/presentation/screens/article_detail_screen.dart';
import 'package:varadhi/features/reels/models.dart';
import 'dart:async';

class AdVideoPlayer extends StatefulWidget {
  final String url;
  const AdVideoPlayer({super.key, required this.url});

  @override
  State<AdVideoPlayer> createState() => _AdVideoPlayerState();
}

class _AdVideoPlayerState extends State<AdVideoPlayer> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _controller.setLooping(true);
          _controller.setVolume(0);
          _controller.play();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _controller.value.isInitialized
        ? AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          )
        : const AspectRatio(
            aspectRatio: 16 / 9,
            child: Center(child: CircularProgressIndicator()),
          );
  }
}

class AdCard extends ConsumerStatefulWidget {
  final AdModel ad;

  const AdCard({super.key, required this.ad});

  @override
  ConsumerState<AdCard> createState() => _AdCardState();
}

class _AdCardState extends ConsumerState<AdCard> {
  bool _impressionLogged = false;

  Future<void> _launchUrl() async {
    try {
      await ref
          .read(adsRepositoryProvider)
          .trackAdEvent(adId: widget.ad.id, eventType: 'click');
    } catch (_) {}

    if (widget.ad.destinationUrl.isEmpty) return;
    final uri = Uri.tryParse(widget.ad.destinationUrl);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('ad_${widget.ad.id}'),
      onVisibilityChanged: (info) {
        if (!_impressionLogged && info.visibleFraction > 0.5) {
          _impressionLogged = true;
          try {
            ref
                .read(adsRepositoryProvider)
                .trackAdEvent(adId: widget.ad.id, eventType: 'impression');
          } catch (_) {}
        }
      },
      child: GestureDetector(
        onTap: _launchUrl,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              if (widget.ad.imageUrl.isNotEmpty)
                widget.ad.adType == 'video'
                    ? AdVideoPlayer(url: widget.ad.imageUrl)
                    : AspectRatio(
                        aspectRatio: 16 / 9,
                        child: CustomNetworkImage(
                          imageUrl: widget.ad.imageUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'AD',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuoteCard extends StatelessWidget {
  final Map<String, dynamic> quote;

  const QuoteCard({super.key, required this.quote});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = quote['text']?.toString() ?? '';
    final author = quote['author']?.toString() ?? 'Unknown';

    if (text.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A24) : const Color(0xFFF0F4F8),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.format_quote,
            size: 40,
            color: AppColors.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 18,
              fontStyle: FontStyle.italic,
              height: 1.5,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '- $author',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PosterCard extends StatelessWidget {
  final Map<String, dynamic> poster;
  final double? width;

  const PosterCard({super.key, required this.poster, this.width});

  @override
  Widget build(BuildContext context) {
    final imageUrl = poster['image_url']?.toString() ?? '';
    if (imageUrl.isEmpty) return const SizedBox.shrink();

    Widget card = Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: CustomNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: card);
    }
    return card;
  }
}

class PostersCarousel extends StatelessWidget {
  final List<Map<String, dynamic>> posters;

  const PostersCarousel({super.key, required this.posters});

  @override
  Widget build(BuildContext context) {
    if (posters.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Icon(Icons.image, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'పోస్టర్లు (Posters)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 320,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            itemCount: posters.length,
            itemBuilder: (context, index) {
              return PosterCard(poster: posters[index], width: 220);
            },
          ),
        ),
      ],
    );
  }
}

class RecommendationsCarousel extends ConsumerStatefulWidget {
  final List<core_model.Article> recommendations;

  const RecommendationsCarousel({super.key, required this.recommendations});

  @override
  ConsumerState<RecommendationsCarousel> createState() =>
      _RecommendationsCarouselState();
}

class _RecommendationsCarouselState
    extends ConsumerState<RecommendationsCarousel> {
  final Set<String> _loggedImpressions = {};

  void _onArticleTap(core_model.Article article, int index) {
    try {
      ref.read(homeRepositoryProvider).trackClick(article.id);
    } catch (_) {}

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ArticleDetailScreen(initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.recommendations.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Icon(Icons.recommend, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Recommended for You',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            itemCount: widget.recommendations.length,
            itemBuilder: (context, index) {
              final article = widget.recommendations[index];
              return VisibilityDetector(
                key: Key('rec_${article.id}'),
                onVisibilityChanged: (info) {
                  if (!_loggedImpressions.contains(article.id) &&
                      info.visibleFraction > 0.5) {
                    _loggedImpressions.add(article.id);
                    try {
                      ref
                          .read(homeRepositoryProvider)
                          .trackImpression(article.id);
                    } catch (_) {}
                  }
                },
                child: GestureDetector(
                  onTap: () => _onArticleTap(article, index),
                  child: Container(
                    width: 160,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 8.0,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : AppColors.cardLight,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 100,
                          width: double.infinity,
                          child:
                              article.imageUrl != null &&
                                  article.imageUrl!.isNotEmpty
                              ? CustomNetworkImage(
                                  imageUrl: article.imageUrl!,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: Colors.grey.withValues(alpha: 0.2),
                                ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              article.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class VideoThumbnailCarousel extends StatefulWidget {
  final List<VideoItem> videos;
  final Function(int) onTap;
  final String title;
  final IconData icon;

  const VideoThumbnailCarousel({
    super.key,
    required this.videos,
    required this.onTap,
    required this.title,
    required this.icon,
  });

  @override
  State<VideoThumbnailCarousel> createState() => _VideoThumbnailCarouselState();
}

class _VideoThumbnailCarouselState extends State<VideoThumbnailCarousel> {
  final ScrollController _scrollController = ScrollController();
  Timer? _timer;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  void _startAutoScroll() {
    if (widget.videos.length <= 1) return;
    
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_scrollController.hasClients) return;
      
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;
      
      if (currentScroll >= maxScroll - 50) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      } else {
        _scrollController.animateTo(
          currentScroll + 160,
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.videos.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Icon(widget.icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: widget.videos.length,
              itemBuilder: (context, index) {
                final video = widget.videos[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => widget.onTap(index),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 150,
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (video.thumbnail?.isNotEmpty == true)
                            CustomNetworkImage(
                              imageUrl: video.thumbnail!,
                              fit: BoxFit.cover,
                            )
                          else
                            const ColoredBox(
                              color: Color(0xFFE5E7EB),
                              child: Center(child: Icon(Icons.play_circle_outline)),
                            ),
                          const Center(
                            child: Icon(
                              Icons.play_circle_fill,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                          if (video.isLive)
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.breaking,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'LIVE',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.black87, Colors.transparent],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                              ),
                              child: Text(
                                video.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
