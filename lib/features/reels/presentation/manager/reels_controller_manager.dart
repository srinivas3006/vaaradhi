import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';
import 'package:varadhi/features/reels/models.dart';

/// Unified controller wrapping either a [YoutubePlayerController] or a
/// [VideoPlayerController].  Exposes a player-agnostic surface so the UI
/// layer never touches player-specific APIs.
///
/// Phase 2: when the backend starts returning `video_url`, the manager will
/// automatically create the native branch — no UI changes needed.
class ReelController {
  ReelController._({
    required this.isYoutube,
    this.isUnplayable = false,
    this.videoPlayerController,
  });

  final bool isYoutube;
  final bool isUnplayable;
  final VideoPlayerController? videoPlayerController;

  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Factory constructors
  // ---------------------------------------------------------------------------

  /// Creates a YouTube placeholder (controller is initialized locally in UI).
  factory ReelController.youtube(String videoId) {
    return ReelController._(
      isYoutube: true,
    );
  }

  /// Creates a native-video-backed controller.
  factory ReelController.native(String url, {bool autoPlay = false, bool isMuted = false, VoidCallback? onReady}) {
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    final reel = ReelController._(
      isYoutube: false,
      videoPlayerController: controller,
    );
    controller.initialize().then((_) {
      if (reel._disposed) return; // Race condition fix
      controller.setLooping(true);
      controller.setVolume(isMuted ? 0.0 : 1.0);
      if (autoPlay) controller.play();
      onReady?.call();
    }).catchError((Object e) {
      if (kDebugMode) debugPrint('[ReelController.native] init error: $e');
    });
    return reel;
  }

  /// Creates a shell for items with no playable URL/ID.
  factory ReelController.unplayable() {
    return ReelController._(
      isYoutube: false,
      isUnplayable: true,
    );
  }

  // ---------------------------------------------------------------------------
  // State queries
  // ---------------------------------------------------------------------------

  bool get isInitialized {
    if (_disposed || isUnplayable) return false;
    if (isYoutube) return false; // Handled locally by UI
    return videoPlayerController?.value.isInitialized ?? false;
  }

  bool get isPlaying {
    if (_disposed || isUnplayable) return false;
    if (isYoutube) return false; // Handled locally by UI
    return videoPlayerController?.value.isPlaying ?? false;
  }

  // ---------------------------------------------------------------------------
  // Playback
  // ---------------------------------------------------------------------------

  void play() {
    if (_disposed || isUnplayable || isYoutube) return;
    videoPlayerController?.play();
  }

  void pause() {
    if (_disposed || isUnplayable || isYoutube) return;
    videoPlayerController?.pause();
  }

  void setMute(bool mute) {
    if (_disposed || isUnplayable || isYoutube) return;
    videoPlayerController?.setVolume(mute ? 0.0 : 1.0);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (isUnplayable || isYoutube) return;
    
    final vp = videoPlayerController;
    if (vp != null) {
      // Safe dispose pattern
      Future.microtask(() => vp.dispose()).catchError((_) {});
    }
  }
}

/// Manages a sliding window of [ReelController]s keyed by [VideoItem.id].
///
/// Invariant: at most **5** controllers live at any time (current ± 2).
/// Controllers outside the window are disposed eagerly.
class ReelsControllerManager {
  final Map<String, ReelController> _controllers = {};

  /// Ordered list of reel IDs currently in the cache, for window math.
  /// We track which IDs map to which logical indices so disposal decisions
  /// use the *reel identity*, not the PageView index.
  final Map<String, int> _indexById = {};

  /// Global mute state applied to all controllers
  final ValueNotifier<bool> isMuted = ValueNotifier<bool>(false);

  Timer? _disposalTimer;
  final Set<String> _pendingDisposal = {};

  // ---------------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------------

  ReelController? getController(String reelId) => _controllers[reelId];

  bool hasController(String reelId) => _controllers.containsKey(reelId);

  void toggleMute() {
    isMuted.value = !isMuted.value;
    for (final controller in _controllers.values) {
      controller.setMute(isMuted.value);
    }
  }

  // ---------------------------------------------------------------------------
  // Window management
  // ---------------------------------------------------------------------------

  /// Call on every page change.  Ensures controllers exist for
  /// `[currentIndex - 2 .. currentIndex + 2]` and disposes the rest.
  void updateWindow(
    int currentIndex,
    List<VideoItem> reels, {
    VoidCallback? onControllerReady,
  }) {
    final windowStart = (currentIndex - 2).clamp(0, reels.length - 1);
    final windowEnd = (currentIndex + 2).clamp(0, reels.length - 1);

    final idsInWindow = <String>{};
    for (int i = windowStart; i <= windowEnd; i++) {
      idsInWindow.add(reels[i].id);
      _pendingDisposal.remove(reels[i].id); // Remove if it re-entered the window
    }

    // Queue controllers outside the window for disposal
    final idsToRemove = _controllers.keys
        .where((id) => !idsInWindow.contains(id))
        .toList(growable: false);
    for (final id in idsToRemove) {
      _pendingDisposal.add(id);
    }

    // Debounce actual disposal
    _disposalTimer?.cancel();
    if (_pendingDisposal.isNotEmpty) {
      _disposalTimer = Timer(const Duration(milliseconds: 200), () {
        for (final id in _pendingDisposal) {
          _controllers[id]?.dispose();
          _controllers.remove(id);
          _indexById.remove(id);
        }
        _pendingDisposal.clear();
      });
    }

    // Initialize controllers inside the window that don't exist yet.
    for (int i = windowStart; i <= windowEnd; i++) {
      final reel = reels[i];
      if (_controllers.containsKey(reel.id)) {
        _indexById[reel.id] = i;
        continue;
      }
      final autoPlay = i == currentIndex;
      _controllers[reel.id] = _createController(
        reel,
        autoPlay: autoPlay,
        onReady: onControllerReady,
      );
      _indexById[reel.id] = i;
    }
  }

  ReelController _createController(
    VideoItem reel, {
    bool autoPlay = false,
    VoidCallback? onReady,
  }) {
    if (reel.isYouTube && reel.youtubeVideoId != null && reel.youtubeVideoId!.isNotEmpty) {
      return ReelController.youtube(reel.youtubeVideoId!);
    }
    if (reel.url.isNotEmpty) {
      return ReelController.native(reel.url, autoPlay: autoPlay, isMuted: isMuted.value, onReady: onReady);
    }
    return ReelController.unplayable();
  }

  // ---------------------------------------------------------------------------
  // Playback helpers
  // ---------------------------------------------------------------------------

  void play(String reelId) {
    for (final entry in _controllers.entries) {
      if (entry.key == reelId) {
        entry.value.play();
      } else {
        entry.value.pause();
      }
    }
  }

  void pause(String reelId) => _controllers[reelId]?.pause();

  void pauseAll() {
    for (final controller in _controllers.values) {
      controller.pause();
    }
  }

  void disposeAll() {
    _disposalTimer?.cancel();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    _indexById.clear();
    _pendingDisposal.clear();
  }
}
