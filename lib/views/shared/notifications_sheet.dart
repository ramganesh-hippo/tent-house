// lib/views/shared/notifications_sheet.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/app_notification_model.dart';
import '../../core/theme/app_theme.dart';
import 'widgets/app_widgets.dart';

class NotificationsSheet extends StatelessWidget {
  final List<AppNotificationModel> notifications;
  final VoidCallback onMarkAllRead;
  final VoidCallback? onNotificationTap; // close sheet + go to bookings tab
  final bool isOwner;

  const NotificationsSheet({
    super.key,
    required this.notifications,
    required this.onMarkAllRead,
    this.onNotificationTap,
    this.isOwner = false,
  });

  @override
  Widget build(BuildContext context) {
    final unread = notifications.where((n) => !n.isRead).length;

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
            decoration: BoxDecoration(
              gradient:
                  isOwner ? AppColors.ownerGradient : AppColors.primaryGradient,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              children: [
                const Icon(Icons.notifications_rounded,
                    color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Notifications',
                    style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                ),
                if (unread > 0)
                  TextButton(
                    onPressed: onMarkAllRead,
                    child: Text(
                      'Mark all read',
                      style: GoogleFonts.poppins(
                          color: Colors.white70, fontSize: 12),
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          if (notifications.isEmpty)
            const Expanded(
              child: EmptyState(
                icon: '🔔',
                title: 'No Notifications',
                subtitle: 'You\'ll be notified about\nbooking updates here',
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final n = notifications[i];
                  return _NotifTile(
                    notif: n,
                    onTap: onNotificationTap == null
                        ? null
                        : () {
                            Navigator.pop(context); // close sheet
                            onNotificationTap!();   // navigate to bookings
                          },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final AppNotificationModel notif;
  final VoidCallback? onTap;

  const _NotifTile({required this.notif, this.onTap});

  @override
  Widget build(BuildContext context) {
    final icon  = _icon(notif.type);
    final color = _color(notif.type);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: notif.isRead
                ? AppColors.surface
                : color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: notif.isRead
                  ? Colors.grey.shade100
                  : color.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(icon, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notif.title,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: notif.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (!notif.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                                color: color, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notif.body,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          _timeAgo(notif.createdAt),
                          style: GoogleFonts.poppins(
                              fontSize: 10, color: AppColors.textLight),
                        ),
                        if (onTap != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            '· View details →',
                            style: GoogleFonts.poppins(
                                fontSize: 10, color: color),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _icon(String type) {
    switch (type) {
      case 'booking_request':   return '🛎';
      case 'booking_confirmed': return '✅';
      case 'booking_cancelled': return '❌';
      case 'booking_completed': return '🎉';
      default:                  return '🔔';
    }
  }

  Color _color(String type) {
    switch (type) {
      case 'booking_request':   return AppColors.secondary;
      case 'booking_confirmed': return AppColors.success;
      case 'booking_cancelled': return AppColors.error;
      case 'booking_completed': return AppColors.primary;
      default:                  return AppColors.primary;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1)  return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    if (diff.inDays < 7)     return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
