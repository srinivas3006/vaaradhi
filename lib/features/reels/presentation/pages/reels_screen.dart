
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import 'package:varadhi/features/reels/presentation/bloc/reels_cubit.dart';
import 'package:varadhi/features/reels/presentation/bloc/reels_state.dart';
import 'package:varadhi/core/models/article.dart';
import 'package:varadhi/core/state/saved_articles_cubit.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  late PageController _pageController;
  int _currentIndex = 0;

  final List<VideoPlayerController?> _controllers = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<ReelsCubit>().state;
      if (state is! ReelsLoaded) {
        context.read<ReelsCubit>().fetchReels();
      }
    });
  }

  void _initializeController(int index, List<Article> reels) {
    if (index >= 0 && index < reels.length && _controllers.length > index && _controllers[index] == null) {
      final reel = reels[index];
      
      // If it is a YouTube video, we will use HtmlWidget (iframe), so no VideoPlayerController is needed
      if (reel.youtubeVideoId != null && reel.youtubeVideoId!.isNotEmpty) {
        return;
      }
      
      final videoUrl = reel.youtubeUrl ?? reel.imageUrl;
      if (videoUrl.isEmpty || videoUrl.contains('youtube.com') || videoUrl.contains('youtu.be')) return;
      
      final controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      _controllers[index] = controller;
      controller.initialize().then((_) {
        controller.setLooping(true);
        if (mounted) {
          setState(() {});
          if (index == _currentIndex) {
            controller.play();
          }
        }
      });
    }
  }

  void _disposeController(int index, int maxLen) {
    if (index >= 0 && index < maxLen && index < _controllers.length && _controllers[index] != null) {
      _controllers[index]!.dispose();
      _controllers[index] = null;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (var controller in _controllers) {
      controller?.dispose();
    }
    super.dispose();
  }

  void _onPageChanged(int index, List<Article> reels) {
    setState(() {
      if (_currentIndex < _controllers.length) {
        _controllers[_currentIndex]?.pause();
      }
      _currentIndex = index;
      _initializeController(index, reels);
      _initializeController(index + 1, reels);
      _disposeController(index - 2, reels.length);
      _disposeController(index + 2, reels.length);
      
      if (_currentIndex < _controllers.length) {
        _controllers[_currentIndex]?.play();
      }
      
      final state = context.read<ReelsCubit>().state;
      if (state is ReelsLoaded) {
        if (index >= state.reels.length - 2 && state.nextCursor != null) {
          context.read<ReelsCubit>().fetchMoreReels();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocBuilder<ReelsCubit, ReelsState>(
        builder: (context, state) {
          if (state is ReelsLoading || state is ReelsInitial) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is ReelsError) {
            return Center(child: Text(state.message, style: const TextStyle(color: Colors.white)));
          }

          if (state is ReelsLoaded) {
            final reels = state.reels;

            if (reels.isEmpty) {
              return const Center(child: Text("No shorts available.", style: TextStyle(color: Colors.white)));
            }

            while (_controllers.length < reels.length) {
              _controllers.add(null);
            }

            if (_controllers.isNotEmpty && _controllers[0] == null && _currentIndex == 0) {
              _initializeController(0, reels);
              _initializeController(1, reels);
            }

            return Stack(
              children: [
                PageView.builder(
                  scrollDirection: Axis.vertical,
                  controller: _pageController,
                  onPageChanged: (idx) => _onPageChanged(idx, reels),
                  itemCount: reels.length,
                  itemBuilder: (context, index) {
                    final reel = reels[index];
                    final isYoutube = reel.youtubeVideoId != null && reel.youtubeVideoId!.isNotEmpty;
                    final controller = _controllers.length > index ? _controllers[index] : null;

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        if (isYoutube)
                          _currentIndex == index
                              ? Center(
                                  child: HtmlWidget(
                                    '<iframe src="https://www.youtube.com/embed/${reel.youtubeVideoId}?autoplay=1&mute=0&controls=0&rel=0&loop=1&playlist=${reel.youtubeVideoId}" width="100%" height="100%" style="border:none; width:100%; height:100%;" allow="autoplay; encrypted-media" allowfullscreen></iframe>',
                                    key: ValueKey('yt_$index'),
                                  ),
                                )
                              : Container(
                                  color: Colors.black,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      if (reel.imageUrl.isNotEmpty)
                                        Image.network(reel.imageUrl, fit: BoxFit.cover)
                                      else
                                        const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                                      Center(
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.5),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.play_arrow, color: Colors.white, size: 40),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                        else
                          controller != null && controller.value.isInitialized
                              ? GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (controller.value.isPlaying) {
                                        controller.pause();
                                      } else {
                                        controller.play();
                                      }
                                    });
                                  },
                                  child: SizedBox.expand(
                                    child: FittedBox(
                                      fit: BoxFit.cover,
                                      child: SizedBox(
                                        width: controller.value.size.width,
                                        height: controller.value.size.height,
                                        child: VideoPlayer(controller),
                                      ),
                                    ),
                                  ),
                                )
                              : Container(
                                  color: Colors.black,
                                  child: Center(
                                    child: reel.imageUrl.isNotEmpty
                                        ? Image.network(reel.imageUrl, fit: BoxFit.cover)
                                        : const CircularProgressIndicator(color: AppColors.primary),
                                  ),
                                ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                            padding: const EdgeInsets.all(16.0),
                            child: SafeArea(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 20,
                                              backgroundColor: Colors.white24,
                                              child: Text(
                                                reel.authorName.isNotEmpty ? reel.authorName[0] : 'S',
                                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              reel.authorName.isNotEmpty ? reel.authorName : 'Shorts',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.white24,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: const Text('Follow', style: TextStyle(color: Colors.white, fontSize: 12)),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          reel.title,
                                          style: const TextStyle(color: Colors.white, fontSize: 14),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _buildInteractionButton(
                                        icon: Icons.favorite_border,
                                        label: reel.views.isNotEmpty ? reel.views : '0',
                                        onTap: () {},
                                      ),
                                      const SizedBox(height: 16),
                                      _buildInteractionButton(
                                        icon: Icons.comment_outlined,
                                        label: '0',
                                        onTap: () {},
                                      ),
                                      const SizedBox(height: 16),
                                      BlocBuilder<SavedArticlesCubit, List<Article>>(
                                        builder: (context, savedState) {
                                          final isSaved = context.read<SavedArticlesCubit>().isSaved(reel.id);
                                          return _buildInteractionButton(
                                            icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                                            label: 'Save',
                                            onTap: () => context.read<SavedArticlesCubit>().toggleSave(reel),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      _buildInteractionButton(
                                        icon: Icons.share,
                                        label: 'Share',
                                        onTap: () {
                                          SharePlus.instance.share(ShareParams(text: '${reel.title}\n\nRead more at Varadhi App.'));
                                        },
                                      ),
                                      const SizedBox(height: 24),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (controller != null && controller.value.isInitialized && !controller.value.isPlaying)
                          const Center(
                            child: Icon(Icons.play_arrow, size: 80, color: Colors.white54),
                          ),
                      ],
                    );
                  },
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Reels",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.search, color: Colors.white),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.isFetchingMore)
                  const Positioned(
                    bottom: 20,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildInteractionButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
