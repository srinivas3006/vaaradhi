import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:varadhi/features/reels/models.dart';
import 'package:varadhi/features/reels/presentation/manager/reels_controller_manager.dart';
import 'buffering_indicator.dart';

/// Core video display widget.
///
/// Loading order:
///   1. Cached thumbnail (instant)
///   2. Player initializes in background
///   3. Buffering spinner while buffering
///   4. Thumbnail fades out, player becomes visible
///
/// Gestures:
///   - Tap → toggle play/pause
///   - Double-tap → animated heart
///   - Long-press → pause while held, resume on release
class ReelVideo extends StatefulWidget {
  const ReelVideo({
    super.key,
    required this.reel,
    required this.controller,
    required this.manager,
  });

  final VideoItem reel;
  final ReelController? controller;
  final ReelsControllerManager manager;

  @override
  State<ReelVideo> createState() => _ReelVideoState();
}

class _ReelVideoState extends State<ReelVideo>
    with SingleTickerProviderStateMixin {
  // Heart animation.
  late final AnimationController _heartController;
  late final Animation<double> _heartScale;
  bool _showHeart = false;

  // Long-press state.
  bool _wasPlayingBeforeLongPress = false;

  bool _youtubePlayerReady = false;
  bool _youtubeControllerCreated = false;
  YoutubePlayerController? _youtubeController;
  StreamSubscription<YoutubePlayerValue>? _youtubeSubscription;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _heartScale = Tween<double>(begin: 0.5, end: 1.2).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.elasticOut),
    );
    
    widget.manager.isMuted.addListener(_onMuteChanged);
  }

  void _initYoutube() {
    _youtubeControllerCreated = true;
    _youtubeController = YoutubePlayerController.fromVideoId(
      videoId: widget.reel.youtubeVideoId!,
      autoPlay: true,
      params: YoutubePlayerParams(
        mute: widget.manager.isMuted.value,
        loop: true,
        showControls: false,
        showFullscreenButton: false,
      ),
    );
    _youtubeSubscription = _youtubeController!.listen(_onYoutubeStateChange);
    setState(() {}); // trigger rebuild so YoutubePlayer appears
  }

  void _onYoutubeStateChange(YoutubePlayerValue value) {
    if (!mounted || _youtubeController == null) return;
    
    final isReady = value.playerState != PlayerState.unknown;
    final isPlaying = value.playerState == PlayerState.playing;
    if (isReady && !_youtubePlayerReady) {
      _youtubePlayerReady = true;
      if (_isVisible) {
        _youtubeController!.playVideo();
      }
      setState(() {});
    } else if (isPlaying && !_youtubePlayerReady) {
      setState(() => _youtubePlayerReady = true);
    }
  }

  void _onMuteChanged() {
    if (_youtubeController != null) {
      widget.manager.isMuted.value ? _youtubeController!.mute() : _youtubeController!.unMute();
    }
  }

  @override
  void didUpdateWidget(ReelVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reel.id != widget.reel.id) {
      if (_youtubeController != null) {
        _youtubeSubscription?.cancel();
        _youtubeSubscription = null;
        _youtubeController!.close();
        _youtubeController = null;
        _youtubePlayerReady = false;
        _youtubeControllerCreated = false;
      }
    }
  }

  @override
  void dispose() {
    widget.manager.isMuted.removeListener(_onMuteChanged);
    _heartController.dispose();
    _youtubeSubscription?.cancel();
    _youtubeController?.close();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Gestures
  // ---------------------------------------------------------------------------

  void _togglePlayPause() {
    if (widget.reel.isYouTube) {
      final controller = _youtubeController;
      if (controller == null) return;
      if (controller.value.playerState == PlayerState.playing) {
        controller.pauseVideo();
      } else {
        controller.playVideo();
      }
      return;
    }

    final controller = widget.controller;
    if (controller == null || controller.isUnplayable) return;
    if (controller.isPlaying) {
      widget.manager.pause(widget.reel.id);
    } else {
      widget.manager.play(widget.reel.id);
    }
    setState(() {});
  }

  void _handleDoubleTap() {
    setState(() => _showHeart = true);
    _heartController.forward(from: 0.0).then((_) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _showHeart = false);
      });
    });
  }

  void _onLongPressStart(LongPressStartDetails _) {
    final ctrl = widget.controller;
    if (ctrl == null && _youtubeController == null) return;

    if (widget.reel.isYouTube) {
      if (_youtubeController == null) return;
      _wasPlayingBeforeLongPress = _youtubeController!.value.playerState == PlayerState.playing;
      if (_wasPlayingBeforeLongPress) _youtubeController!.pauseVideo();
    } else {
      if (ctrl == null) return;
      _wasPlayingBeforeLongPress = ctrl.isPlaying;
      if (_wasPlayingBeforeLongPress) {
        widget.manager.pause(widget.reel.id);
        setState(() {});
      }
    }
  }

  void _onLongPressEnd(LongPressEndDetails _) {
    if (!_wasPlayingBeforeLongPress) return;
    if (widget.reel.isYouTube) {
      _youtubeController?.playVideo();
    } else {
      widget.manager.play(widget.reel.id);
      setState(() {});
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final nativeVp = (!widget.reel.isYouTube && widget.controller != null)
        ? widget.controller!.videoPlayerController
        : null;

    return VisibilityDetector(
      key: Key('reel-video-${widget.reel.id}'),
      onVisibilityChanged: (info) {
        final wasVisible = _isVisible;
        _isVisible = info.visibleFraction > 0.5;

        if (widget.reel.isYouTube) {
          if (_isVisible) {
            if (!_youtubeControllerCreated && widget.reel.youtubeVideoId != null) {
              _initYoutube();
            }
            if (!wasVisible && _youtubeController != null && _youtubeController!.value.playerState != PlayerState.unknown && _youtubeController!.value.playerState != PlayerState.playing) {
              _youtubeController!.playVideo();
            }
          } else {
            if (wasVisible && _youtubeController != null && _youtubeController!.value.playerState == PlayerState.playing) {
              _youtubeController!.pauseVideo();
            }
          }
        }
      },
      child: GestureDetector(
        onTap: _togglePlayPause,
        onDoubleTap: _handleDoubleTap,
        onLongPressStart: _onLongPressStart,
        onLongPressEnd: _onLongPressEnd,
        child: Container(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              if (widget.reel.isYouTube && _youtubeController != null)
                YoutubePlayer(
                  controller: _youtubeController!,
                )
              else if (nativeVp != null)
                ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: nativeVp,
                  child: VideoPlayer(nativeVp), // pass as child to avoid rebuilding VideoPlayer
                  builder: (context, value, child) {
                    return Stack(
                      fit: StackFit.expand,
                      alignment: Alignment.center,
                      children: [
                        if (value.isInitialized)
                          FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: value.size.width,
                              height: value.size.height,
                              child: child,
                            ),
                          ),
                        if (value.isInitialized && !value.isPlaying && !value.isBuffering)
                          Container(
                            color: Colors.black.withValues(alpha: 0.25),
                            child: const Center(
                              child: Icon(
                                Icons.play_arrow_rounded,
                                size: 72,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        if (value.isBuffering)
                          const Center(child: BufferingIndicator()),
                      ],
                    );
                  },
                ),
              _buildThumbnailFade(),
              _buildHeartAnimation(),
            ],
          ),
        ),
      ),
    );
  }

  // (Removed _buildVideoLayer, _buildPlayPauseIcon, _buildBufferingOverlay in favor of single ValueListenableBuilder)

  // ---------------------------------------------------------------------------
  // Thumbnail overlay — fades out once player is ready
  // ---------------------------------------------------------------------------

  Widget _buildThumbnailFade() {
    final String? thumbnailUrl = _resolveThumbnailUrl();

    if (thumbnailUrl == null || thumbnailUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    final bool shouldHide = widget.reel.isYouTube 
      ? _youtubePlayerReady 
      : (widget.controller?.isInitialized ?? false);

    return AnimatedOpacity(
      opacity: shouldHide ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 400),
      child: CachedNetworkImage(
        imageUrl: thumbnailUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (_, _) => const Center(child: BufferingIndicator()),
        errorWidget: (_, _, _) => Container(color: Colors.black),
      ),
    );
  }

  String? _resolveThumbnailUrl() {
    final reel = widget.reel;
    if (reel.thumbnail != null && reel.thumbnail!.isNotEmpty) {
      return reel.thumbnail;
    }
    if (reel.youtubeVideoId != null && reel.youtubeVideoId!.isNotEmpty) {
      return 'https://img.youtube.com/vi/${reel.youtubeVideoId}/0.jpg';
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Heart animation (double-tap)
  // ---------------------------------------------------------------------------

  Widget _buildHeartAnimation() {
    if (!_showHeart) return const SizedBox.shrink();

    return Center(
      child: AnimatedBuilder(
        animation: _heartController,
        builder: (context, child) {
          return Transform.scale(
            scale: _heartScale.value,
            child: Opacity(
              opacity: (1.0 - _heartController.value).clamp(0.0, 1.0),
              child: const Icon(Icons.favorite, color: Colors.red, size: 100),
            ),
          );
        },
      ),
    );
  }
}
