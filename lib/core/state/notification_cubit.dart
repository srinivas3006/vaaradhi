import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';

class NotificationState {
  final int unreadCount;
  final bool isEnabled;

  const NotificationState({
    required this.unreadCount,
    required this.isEnabled,
  });

  NotificationState copyWith({
    int? unreadCount,
    bool? isEnabled,
  }) {
    return NotificationState(
      unreadCount: unreadCount ?? this.unreadCount,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}

class NotificationCubit extends Cubit<NotificationState> {
  static const String _notifKey = 'notifications_enabled';
  final ApiClient? apiClient;

  NotificationCubit({this.apiClient}) : super(const NotificationState(unreadCount: 0, isEnabled: true)) {
    _loadState();
    fetchUnreadCount();
  }

  Future<void> fetchUnreadCount() async {
    if (apiClient == null) return;
    try {
      final res = await apiClient!.dio.get('/notifications/inbox/unread-count/');
      int count = 0;
      if (res.data is Map) {
         final d = res.data['data'] ?? res.data;
         count = d['unread_count'] ?? d['count'] ?? 0;
      }
      emit(state.copyWith(unreadCount: count));
    } catch (_) {}
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final isEnabled = prefs.getBool(_notifKey) ?? true;
    emit(state.copyWith(isEnabled: isEnabled));
  }

  Future<void> toggleNotifications(bool isEnabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifKey, isEnabled);
    emit(state.copyWith(isEnabled: isEnabled));
  }

  void markAllRead() {
    emit(state.copyWith(unreadCount: 0));
  }

  void receiveNewNotification() {
    emit(state.copyWith(unreadCount: state.unreadCount + 1));
  }
}
