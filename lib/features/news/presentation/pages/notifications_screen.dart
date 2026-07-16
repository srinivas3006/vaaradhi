import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/core/state/notification_cubit.dart';
import 'package:varadhi/core/localization/app_localizations.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Mock notifications data
  late List<Map<String, dynamic>> notifications;

  @override
  void initState() {
    super.initState();
    notifications = [
      {
        'type': 'breaking',
        'title': 'బ్రేకింగ్: భారీ వర్షాల హెచ్చరిక',
        'message': 'రాబోయే 24 గంటల్లో నగరంలో భారీ వర్షాలు కురిసే అవకాశం ఉంది. అప్రమత్తంగా ఉండండి.',
        'time': '5 నిమిషాల క్రితం',
        'isRead': false,
      },
      {
        'type': 'sports',
        'title': 'క్రీడలు: ఫైనల్‌కి చేరిన మన జట్టు',
        'message': 'ఉత్కంఠభరితమైన సెమీ ఫైనల్‌ మ్యాచ్‌లో ఘన విజయం సాధించి ఫైనల్‌కి దూసుకెళ్లిన జట్టు.',
        'time': '2 గంటల క్రితం',
        'isRead': false,
      },
      {
        'type': 'politics',
        'title': 'రాజకీయాలు: కొత్త పథకం ప్రారంభం',
        'message': 'ఈ రోజు ముఖ్యమంత్రి గారు రైతుల కోసం కొత్త సంక్షేమ పథకాన్ని ప్రారంభించారు.',
        'time': '5 గంటల క్రితం',
        'isRead': true,
      },
      {
        'type': 'system',
        'title': 'Varadhi: కొత్త ఫీచర్లు వచ్చాయి!',
        'message': 'మీ కోసం మరింత మెరుగైన డిజైన్ మరియు కొత్త ఈ-పేపర్ ఫీచర్ అందుబాటులోకి వచ్చాయి.',
        'time': '1 రోజు క్రితం',
        'isRead': true,
      },
    ];
  }

  void _markAllRead() {
    setState(() {
      for (var notif in notifications) {
        notif['isRead'] = true;
      }
    });
    // Update global state to clear the red dot on HomeScreen
    context.read<NotificationCubit>().markAllRead();
  }

  void _markAsRead(int index) {
    setState(() {
      notifications[index]['isRead'] = true;
    });
    
    // If all are read, clear the red dot
    if (notifications.every((n) => n['isRead'] == true)) {
      context.read<NotificationCubit>().markAllRead();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: Text(
              l10n.markAllRead,
              style: TextStyle(color: isDark ? AppColors.textSecondary : AppColors.textPrimary),
            ),
          ),
        ],
      ),
      body: notifications.isEmpty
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
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: AppColors.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(
            l10n.noNewNotifications,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: isDark ? AppColors.textDark : AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.allCaughtUp,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(BuildContext context, Map<String, dynamic> notif, bool isDark) {
    final bool isRead = notif['isRead'];
    final String type = notif['type'];
    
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
                        notif['title'],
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
                  notif['message'],
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? AppColors.textSecondary : Colors.black87,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  notif['time'],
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
