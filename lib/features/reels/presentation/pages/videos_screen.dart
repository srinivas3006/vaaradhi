import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/providers/home_providers.dart';
import 'package:varadhi/features/reels/models.dart';
import 'package:varadhi/core/state/location_cubit.dart';

class VideosScreen extends ConsumerStatefulWidget {
  const VideosScreen({super.key});

  @override
  ConsumerState<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends ConsumerState<VideosScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _liveNews = [];
  List<VideoItem> _videos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(homeRepositoryProvider);
      final locState = context.read<LocationCubit>().state;
      
      final live = await repo.getLiveNews();
      final vids = await repo.getVideoPreviews(
        state: locState.stateName,
        district: locState.district,
        city: locState.city,
      );
      if (mounted) {
        setState(() {
          _liveNews = live;
          _videos = vids;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live TV & Videos'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'Live News'), Tab(text: 'Video Feed')],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildLiveList(),
                _buildVideoList(),
              ],
            ),
    );
  }

  Widget _buildLiveList() {
    if (_liveNews.isEmpty) return const Center(child: Text('No Live TV available.'));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _liveNews.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = _liveNews[index];
        return _buildVideoCard(
          title: item['title'] ?? 'Live Broadcast',
          channel: item['channel_name'] ?? 'Varadhi News',
          videoId: item['youtube_video_id'],
          isLive: true,
        );
      },
    );
  }

  Widget _buildVideoList() {
    if (_videos.isEmpty) return const Center(child: Text('No videos available.'));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _videos.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = _videos[index];
        return _buildVideoCard(
          title: item.title,
          channel: item.sourceName ?? 'Varadhi News',
          videoId: item.youtubeVideoId,
          isLive: false,
        );
      },
    );
  }

  Widget _buildVideoCard({required String title, required String channel, String? videoId, required bool isLive}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (videoId != null && videoId.isNotEmpty)
            SizedBox(
              height: 200,
              width: double.infinity,
              child: YoutubePlayer(
                controller: YoutubePlayerController.fromVideoId(
                  videoId: videoId,
                  params: const YoutubePlayerParams(
                    showControls: false,
                    showFullscreenButton: false,
                  ),
                ),
              ),
            )
          else
            Container(height: 200, color: Colors.grey[300], child: const Center(child: Icon(Icons.video_library))),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(channel, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
                    if (isLive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                        child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
