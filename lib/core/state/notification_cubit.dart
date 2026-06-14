import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  NotificationCubit() : super(const NotificationState(unreadCount: 2, isEnabled: true)) {
    _loadState();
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
