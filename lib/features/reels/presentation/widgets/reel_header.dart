import 'package:flutter/material.dart';

/// Pinned header — "Varadhi Shorts" title with search icon.
///
/// Const-constructible. No rebuilds.
class ReelHeader extends StatelessWidget {
  const ReelHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Varadhi Shorts',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.search,
                color: Colors.white,
                shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
              ),
              onPressed: () {
                // ponytail: search not implemented yet
              },
            ),
          ],
        ),
      ),
    );
  }
}
