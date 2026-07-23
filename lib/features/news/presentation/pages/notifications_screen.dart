import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/notification_cubit.dart';
import 'package:varadhi/providers/core_providers.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  List<dynamic> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _fetchNotifications());
  }

  Future<void> _fetchNotifications() async {
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.dio.get('/notifications/inbox/');
      
      dynamic data = res.data;
      List<dynamic> newItems = [];
      if (data is Map<String, dynamic>) {
        if (data['data'] is Map<String, dynamic> && data['data']['results'] is List) {
          newItems = data['data']['results'];
        } else if (data['data'] is List) {
          newItems = data['data'];
        } else if (data['results'] is List) {
          newItems = data['results'];
        }
      }
      
      setState(() {
        notifications = newItems;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _markAllRead() async {
    final unreadIds = notifications
        .where((notification) => notification['is_read'] != true)
        .map((notification) => notification['id']?.toString())
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toList();
    if (unreadIds.isEmpty) return;

    setState(() {
      for (var notif in notifications) {
        notif['is_read'] = true;
      }
    });
    try {
      final client = ref.read(apiClientProvider);
      await Future.wait(
        unreadIds.map((id) => client.dio.post('/notifications/inbox/$id/read/')),
      );
      if (mounted) context.read<NotificationCubit>().fetchUnreadCount();
    } catch (_) {
      // Reload server truth if one or more individual updates failed.
      if (mounted) await _fetchNotifications();
    }
  }

  Future<void> _markAsRead(int index) async {
    if (notifications[index]['is_read'] == true) return;
    
    setState(() {
      notifications[index]['is_read'] = true;
    });

    final id = notifications[index]['id'];
    try {
      final client = ref.read(apiClientProvider);
      await client.dio.post('/notifications/inbox/$id/read/');
      if (mounted) context.read<NotificationCubit>().fetchUnreadCount();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: Text(
              'Mark all read',
              style: TextStyle(color: isDark ? AppColors.textSecondary : AppColors.textPrimary),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? _buildEmptyState(context, isDark)
              : ListView.separated(
                  itemCount: notifications.length,
                  separatorBuilder: (context, index) => Divider(
                height: 1, 
                color: isDark ? Colors.white10 : Colors.black12,
              ),
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return GestureDetector(
                  onTap: () => _markAsRead(index),
                  child: _buildNotificationItem(context, notif, isDark),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: AppColors.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(
            'No new notifications',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: isDark ? AppColors.textDark : AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'You are all caught up!',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(BuildContext context, dynamic notif, bool isDark) {
    final bool isRead = notif['is_read'] == true;
    final String type = (notif['notification_type'] ?? notif['type'] ?? '').toString().toLowerCase();
    
    IconData icon;
    Color iconColor;
    
    switch (type) {
      case 'breaking':
        icon = Icons.campaign;
        iconColor = AppColors.breaking;
        break;
      case 'sports':
        icon = Icons.sports_cricket;
        iconColor = Colors.green;
        break;
      case 'politics':
        icon = Icons.account_balance;
        iconColor = Colors.blue;
        break;
      case 'system':
        icon = Icons.system_update_tv;
        iconColor = AppColors.accent;
        break;
      default:
        icon = Icons.notifications;
        iconColor = AppColors.primary;
    }

    return Container(
      color: isRead 
          ? Colors.transparent 
          : (isDark ? AppColors.primary.withValues(alpha: 0.05) : AppColors.primary.withValues(alpha: 0.05)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Circle
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        notif['title']?.toString() ?? 'No Title',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isRead ? FontWeight.w600 : FontWeight.bold,
                          color: isDark ? AppColors.textDark : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!isRead)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(left: 8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  notif['body']?.toString() ?? notif['message']?.toString() ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? AppColors.textSecondary : Colors.black87,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  notif['created_at']?.toString() ?? notif['time']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
