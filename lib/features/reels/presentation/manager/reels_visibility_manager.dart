import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

class ReelsVisibilityManager {
  bool _isVisible = true;
  bool _isForeground = true;

  bool get shouldPlay => _isVisible && _isForeground;

  void onVisibilityChanged(VisibilityInfo info, VoidCallback onPlay, VoidCallback onPause) {
    final isVisible = info.visibleFraction >= 0.8;
    if (_isVisible != isVisible) {
      _isVisible = isVisible;
      _evaluateState(onPlay, onPause);
    }
  }

  void onLifecycleChanged(AppLifecycleState state, VoidCallback onPlay, VoidCallback onPause) {
    final isForeground = state == AppLifecycleState.resumed;
    if (_isForeground != isForeground) {
      _isForeground = isForeground;
      _evaluateState(onPlay, onPause);
    }
  }

  void _evaluateState(VoidCallback onPlay, VoidCallback onPause) {
    if (shouldPlay) {
      onPlay();
    } else {
      onPause();
    }
  }
}
