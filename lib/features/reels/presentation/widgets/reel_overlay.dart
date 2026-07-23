import 'package:flutter/material.dart';
import 'package:varadhi/features/reels/models.dart';

/// Bottom-left overlay — Way2News style.
///
/// Shows channel avatar, channel name, headline, and duration badge.
/// No "Follow" button (Way2News doesn't have one).
class ReelOverlay extends StatelessWidget {
  const ReelOverlay({super.key, required this.reel});

  final VideoItem reel;

  @override
  Widget build(BuildContext context) {
    final String source =
        (reel.sourceName ?? '').isNotEmpty ? reel.sourceName! : 'Varadhi News';
    final String initial = source[0].toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Channel row.
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white24,
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                source,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (reel.durationSeconds != null) ...[
              const SizedBox(width: 8),
              _DurationBadge(seconds: reel.durationSeconds!),
            ],
          ],
        ),
        const SizedBox(height: 8),
        // Headline.
        Text(
          reel.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.3,
            shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Small pill showing formatted duration (e.g. "0:28").
class _DurationBadge extends StatelessWidget {
  const _DurationBadge({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    final label = '$minutes:${secs.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
