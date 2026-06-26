import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:share_plus/share_plus.dart';
import 'package:varadhi/core/localization/app_localizations.dart';
import 'package:varadhi/core/models/article.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/features/reels/presentation/bloc/reels_cubit.dart';
import 'package:varadhi/features/reels/presentation/bloc/reels_state.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  late PageController _pageController;
  int _currentIndex = 0;

  final List<Article> _reels = [];
  bool _isLoading = true;


  final List<VideoPlayerController?> _controllers = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    context.read<ReelsCubit>().fetchReels();
  }

  void _initializeController(int index) {
    if (index >= 0 && index < _reels.length && _controllers[index] == null) {
      final videoUrl = _reels[index].youtubeUrl ?? _reels[index].imageUrl; // Fallback or parsed
      if (videoUrl.isEmpty) return;
      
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

  void _disposeController(int index) {
    if (index >= 0 && index < _reels.length && _controllers[index] != null) {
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

  void _onPageChanged(int index) {
    setState(() {
      _controllers[_currentIndex]?.pause();
      _currentIndex = index;
      _initializeController(index);
      _initializeController(index + 1);
      _disposeController(index - 2);
      _disposeController(index + 2);
      _controllers[_currentIndex]?.play();
      
      final state = context.read<ReelsCubit>().state;
      if (state is ReelsLoaded && index >= state.reels.length - 2) {
        context.read<ReelsCubit>().fetchMoreReels();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocConsumer<ReelsCubit, ReelsState>(
        listener: (context, state) {
          if (state is ReelsLoaded) {
            setState(() {
              _reels.clear();
              _reels.addAll(state.reels);
              
              while (_controllers.length < _reels.length) {
                _controllers.add(null);
              }
              
              if (_isLoading) {
                _isLoading = false;
                _initializeController(0);
                _initializeController(1);
              }
            });
          }
        },
        builder: (context, state) {
          if (state is ReelsInitial || (state is ReelsLoading && _reels.isEmpty)) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          
          if (_reels.isEmpty) {
            return const Center(
              child: Text(
                'No reels available',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            onPageChanged: _onPageChanged,
            itemCount: _reels.length,
            itemBuilder: (context, index) {
              return _buildReelItem(index);
            },
          );
        },
      ),
    );
  }

  Widget _buildReelItem(int index) {
    final controller = _controllers[index];
    final isInitialized = controller != null && controller.value.isInitialized;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Full Screen Video Player (No padding)
        GestureDetector(
          onTap: () {
            if (isInitialized) {
              setState(() {
                controller.value.isPlaying ? controller.pause() : controller.play();
              });
            }
          },
          child: SizedBox.expand(
            child: isInitialized
                ? FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: controller.value.size.width,
                      height: controller.value.size.height,
                      child: VideoPlayer(controller),
                    ),
                  )
                : const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          ),
        ),

        // Dark Gradient Overlay for Readability (Black 90% -> Transparent)
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.9),
                    Colors.black.withValues(alpha: 0.4),
                    Colors.transparent,
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.4, 0.6, 1.0],
                ),
              ),
            ),
          ),
        ),

        // Play/Pause Overlay Icon
        if (isInitialized && !controller.value.isPlaying)
          Center(
            child: Icon(Icons.play_arrow, size: 80, color: Colors.white.withValues(alpha: 0.5)),
          ),

        // Top Header
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.black.withValues(alpha: 0.2),
              child: Row(
                children: [
                  const Text(
                    'వారధి',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('ఫాలో అయ్యారు! (Followed)'),
                        duration: Duration(seconds: 1),
                      ));
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add, color: Colors.white, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            AppLocalizations.of(context).actionFollow,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Left Content Section
        Positioned(
          left: 16,
          bottom: kBottomNavigationBarHeight + 30, // Persistent Nav Padding Fix
          right: 80, // Leave room for action nodes
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFFF5A00), width: 2),
                      image: DecorationImage(
                        image: NetworkImage(_reels[index].imageUrl.isNotEmpty ? _reels[index].imageUrl : 'https://i.pravatar.cc/100'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _reels[index].authorName.isNotEmpty ? _reels[index].authorName : AppLocalizations.of(context).publisherName,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _reels[index].category.isNotEmpty ? _reels[index].category : AppLocalizations.of(context).specialNews,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _reels[index].title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 2))],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                _reels[index].timeAgo,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),

        // Right Action Buttons
        Positioned(
          right: 16,
          bottom: kBottomNavigationBarHeight + 30, // Persistent Nav Padding Fix
          child: _ActionNodesWidget(),
        ),
      ],
    );
  }
}

// Stateful Action Nodes for individual Reel interaction
class _ActionNodesWidget extends StatefulWidget {
  @override
  State<_ActionNodesWidget> createState() => _ActionNodesWidgetState();
}

class _ActionNodesWidgetState extends State<_ActionNodesWidget> {
  bool isLiked = false;
  bool isSaved = false;
  int likeCount = 12000;

  void _toggleLike() {
    setState(() {
      isLiked = !isLiked;
      isLiked ? likeCount++ : likeCount--;
    });
  }

  void _toggleSave() {
    setState(() {
      isSaved = !isSaved;
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isSaved ? 'వార్త సేవ్ చేయబడింది' : 'సేవ్ నుండి తీసివేయబడింది'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _shareReel() {
    SharePlus.instance.share(ShareParams(text: 'వారధి యాప్‌లో తాజా వార్తలు చూడండి!\n\n👉 పూర్తి వార్త: www.varadhi.app/reels/123'));
  }

  @override
  Widget build(BuildContext context) {
    String formattedLikes = likeCount > 999 ? '${(likeCount / 1000).toStringAsFixed(1)}K' : likeCount.toString();

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildFrostedActionNode(
          icon: isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
          label: formattedLikes,
          iconColor: isLiked ? AppColors.primary : Colors.white,
          onTap: _toggleLike,
        ),
        const SizedBox(height: 16),
        _buildFrostedActionNode(
          icon: isSaved ? Icons.bookmark : Icons.bookmark_outline,
          label: AppLocalizations.of(context).actionSave,
          iconColor: isSaved ? AppColors.primary : Colors.white,
          onTap: _toggleSave,
        ),
        const SizedBox(height: 16),
        _buildFrostedActionNode(
          icon: Icons.share_outlined,
          label: AppLocalizations.of(context).actionShare,
          iconColor: Colors.white,
          onTap: _shareReel,
        ),
      ],
    );
  }

  Widget _buildFrostedActionNode({required IconData icon, required String label, required Color iconColor, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(color: Colors.black87, blurRadius: 2, offset: Offset(0, 1))],
            ),
          ),
        ],
      ),
    );
  }
}
