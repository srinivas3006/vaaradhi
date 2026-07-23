import 'package:flutter/material.dart';
import 'package:varadhi/features/reels/models.dart';
import 'package:varadhi/features/reels/presentation/manager/reels_controller_manager.dart';
import 'reel_overlay.dart';
import 'reel_video.dart';

/// A single page within the vertical [PageView].
///
/// Composes the video player, a large bottom gradient for readability,
/// and the info overlay (left).
class ReelPage extends StatefulWidget {
  const ReelPage({
    super.key,
    required this.reel,
    required this.controller,
    required this.manager,
  });

  final VideoItem reel;
  final ReelController? controller;
  final ReelsControllerManager manager;

  @override
  State<ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends State<ReelPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Video / thumbnail layer.
        ReelVideo(
          reel: widget.reel,
          controller: widget.controller,
          manager: widget.manager,
        ),
        // Bottom gradient + overlay + actions.
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.3),
                  Colors.black.withValues(alpha: 0.8),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
            padding: const EdgeInsets.only(
              left: 16,
              right: 8,
              bottom: 24,
              top: 60,
            ),
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: ReelOverlay(reel: widget.reel)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
