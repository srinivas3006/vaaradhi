import 'package:flutter/foundation.dart';

class FirebaseService {
  static bool _initialized = false;
  static Future<void> init() async {
    if (_initialized) return;
    try {
      // Firebase core initialization is now handled in main.dart
      // Additional Firebase setup (like Crashlytics, Remote Config) can go here
      _initialized = true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Firebase init error: $e');
      }
    }
  }
}
