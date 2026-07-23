import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:varadhi/features/reels/models.dart';
import 'package:varadhi/features/reels/presentation/manager/reels_controller_manager.dart';
import 'package:varadhi/features/reels/presentation/manager/reels_visibility_manager.dart';
import '../widgets/reel_page.dart';

class StandaloneReelsScreen extends StatefulWidget {
  final List<VideoItem> reels;
  final int initialIndex;

  const StandaloneReelsScreen({
    super.key,
    required this.reels,
    this.initialIndex = 0,
  });

  @override
  State<StandaloneReelsScreen> createState() => _StandaloneReelsScreenState();
}

class _StandaloneReelsScreenState extends State<StandaloneReelsScreen> with WidgetsBindingObserver {
  late final PageController _pageController;
  late final ReelsControllerManager _controllerManager;
  late final ReelsVisibilityManager _visibilityManager;

  late int _currentIndex;
  bool _didInitWindow = false;
  String _currentReelId = '';
  double _currentPageValue = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    _currentIndex = widget.initialIndex;
    _currentPageValue = widget.initialIndex.toDouble();
    _pageController = PageController(initialPage: _currentIndex);
    _pageController.addListener(() {
      if (mounted) {
        setState(() {
          _currentPageValue = _pageController.page ?? _currentIndex.toDouble();
        });
      }
    });
    _controllerManager = ReelsControllerManager();
    _visibilityManager = ReelsVisibilityManager();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initWindow();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visibilityManager.onLifecycleChanged(
      state,
      () => _controllerManager.play(_currentReelId),
      () => _controllerManager.pauseAll(),
    );
  }

  void _initWindow() {
    if (widget.reels.isEmpty || _didInitWindow) return;
    _didInitWindow = true;
    _currentReelId = widget.reels[_currentIndex].id;
    _controllerManager.updateWindow(
      _currentIndex,
      widget.reels,
      onControllerReady: _rebuild,
    );
    
  }

  void _onPageChanged(int index) {
    _controllerManager.pause(_currentReelId);
    _currentIndex = index;
    _currentReelId = widget.reels[index].id;

    _controllerManager.updateWindow(index, widget.reels, onControllerReady: _rebuild);

    if (_visibilityManager.shouldPlay) {
      _controllerManager.play(_currentReelId);
    }
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _controllerManager.disposeAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reels.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const BackButton(color: Colors.white),
        ),
        body: const Center(child: Text('No videos available.', style: TextStyle(color: Colors.white))),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          VisibilityDetector(
            key: const Key('standalone-reels-visibility-detector'),
            onVisibilityChanged: (info) {
              _visibilityManager.onVisibilityChanged(
                info,
                () => _controllerManager.play(_currentReelId),
                () => _controllerManager.pause(_currentReelId),
              );
            },
            child: PageView.builder(
              scrollDirection: Axis.vertical,
              controller: _pageController,
              pageSnapping: true,
              physics: const ClampingScrollPhysics(),
              onPageChanged: _onPageChanged,
              itemCount: widget.reels.length,
              itemBuilder: (context, index) {
                final reel = widget.reels[index];
                final double delta = index - _currentPageValue;
                final double rotationAngle = (delta * (3.14159 / 4)).clamp(-1.5708, 1.5708);

                return Transform(
                  alignment: delta >= 0 ? Alignment.topCenter : Alignment.bottomCenter,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(rotationAngle),
                  child: ReelPage(
                    key: ValueKey(reel.id),
                    reel: reel,
                    controller: _controllerManager.getController(reel.id),
                    manager: _controllerManager,
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 8,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, shadows: [Shadow(color: Colors.black54, blurRadius: 4)]),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
