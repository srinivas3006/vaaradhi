import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:get_it/get_it.dart';
import 'package:flutter/foundation.dart';
import '../../firebase_options.dart';
// Note: We might need to handle routing deeply based on payload.
// Let's implement a basic handler for now.

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (!DefaultFirebaseOptions.isConfigured) return;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Optionally handle background message analytics here
}

class NotificationService {
  NotificationService._();
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;

  FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  String? _currentToken;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    // Android initialization for local notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _local.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload != null && payload.isNotEmpty) {
          _handleTap(payload);
        }
      },
    );

    if (kIsWeb) {
      debugPrint('NotificationService: Firebase Messaging is not supported or configured on Web.');
      return;
    }

    _fcm = FirebaseMessaging.instance;

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Request permissions (iOS)
    if (!kIsWeb && Platform.isIOS) {
      await _fcm?.requestPermission(alert: true, badge: true, sound: true);
    }

    // Foreground message handling
    FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
      _showLocalNotification(msg);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
      _handleTapFromMessage(msg);
    });

    // Token handling
    _fcm?.getToken().then((token) {
      _currentToken = token;
    });

    _fcm?.onTokenRefresh.listen((token) {
      _currentToken = token;
    });

    // Handle when app opened from terminated state
    final initialMessage = await _fcm?.getInitialMessage();
    if (initialMessage != null) {
      _handleTapFromMessage(initialMessage);
    }
}
  /// The existing backend accepts this token during login/register. Keeping it
  /// here avoids calling a non-existent device-registration endpoint.
  Future<String?> currentToken() async {
    if (!_initialized || _fcm == null || kIsWeb) return null;
    return _currentToken ??= await _fcm!.getToken();
  }

  Future<void> _showLocalNotification(RemoteMessage msg) async {
    final notification = msg.notification;
    if (notification == null) return;
    final title = notification.title ?? '';
    final body = notification.body ?? '';
    final payload = msg.data['route'] ?? msg.data['payload'] ?? '';

    const androidDetails = AndroidNotificationDetails(
      'varadhi_channel',
      'Varadhi Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _local.show(id: 0, title: title, body: body, notificationDetails: details, payload: payload);
  }

  void _handleTapFromMessage(RemoteMessage msg) {
    final payload = msg.data['route'] ?? msg.data['payload'] ?? '';
    if (payload.isNotEmpty) _handleTap(payload);
  }

  void _handleTap(String payload) {
    // Basic implementation for deep linking if we need it
    // E.g. GlobalKey<NavigatorState>.currentState.pushNamed(...)
    debugPrint("Notification Tapped with payload: $payload");
  }

}
