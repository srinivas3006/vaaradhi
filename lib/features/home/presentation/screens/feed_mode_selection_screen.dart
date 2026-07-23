import 'package:flutter/material.dart';
import 'package:varadhi/core/theme/app_theme.dart';

import 'feed_screen.dart';

/// Shown after location setup. Readers can browse either feed before entering
/// the regular Home screen and its bottom navigation.
class FeedModeSelectionScreen extends StatefulWidget {
  const FeedModeSelectionScreen({super.key});

  @override
  State<FeedModeSelectionScreen> createState() =>
      _FeedModeSelectionScreenState();
}

class _FeedModeSelectionScreenState extends State<FeedModeSelectionScreen> {
  bool _isLocal = false;

  void _closeToHome() {
    Navigator.pushReplacementNamed(context, '/main');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _closeToHome();
      },
      child: Scaffold(
        backgroundColor:
            isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _FeedModeSwitch(
                        isLocal: _isLocal,
                        onChanged: (isLocal) {
                          if (_isLocal != isLocal) {
                            setState(() => _isLocal = isLocal);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FeedScreen(
                  key: ValueKey(_isLocal),
                  initialLocal: _isLocal,
                  showAppBar: false,
                  showFeedControls: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedModeSwitch extends StatelessWidget {
  final bool isLocal;
  final ValueChanged<bool> onChanged;

  const _FeedModeSwitch({required this.isLocal, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              label: 'Main',
              icon: Icons.home_outlined,
              selected: !isLocal,
              onTap: () => onChanged(false),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeButton(
              label: 'Local',
              icon: Icons.location_on_outlined,
              selected: isLocal,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label feed',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
