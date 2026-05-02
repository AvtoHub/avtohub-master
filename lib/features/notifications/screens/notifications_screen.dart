import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/models/notification_model.dart';
import '../../../core/providers/notifications_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.notifications,
            style: AppTextStyles.headlineMedium),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, size: 20.r),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final uid = FirebaseAuth.instance.currentUser?.uid;
              if (uid != null) markAllNotificationsRead(uid);
            },
            child: Text(AppStrings.markAllRead,
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.primary)),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(AppColors.primary)),
        ),
        error: (_, __) => Center(
          child: Text(AppStrings.errorLoadingData,
              style: AppTextStyles.bodyMedium),
        ),
        data: (notifs) {
          if (notifs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notifications_off_outlined,
                      size: 56.r, color: AppColors.textTertiary),
                  16.verticalSpace,
                  Text(AppStrings.noNotifications,
                      style: AppTextStyles.headlineMedium),
                ],
              ),
            );
          }
          return ListView.separated(
            padding:
                EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            itemCount: notifs.length,
            separatorBuilder: (_, __) => 8.verticalSpace,
            itemBuilder: (ctx, i) {
              final notif = notifs[i];
              return _NotificationCard(notification: notif);
            },
          );
        },
      ),
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  final AppNotification notification;

  const _NotificationCard({required this.notification});

  IconData get _icon {
    switch (notification.type) {
      case NotificationType.newRequest:
        return Icons.notification_important_rounded;
      case NotificationType.offerAccepted:
        return Icons.check_circle_rounded;
      case NotificationType.chat:
        return Icons.chat_bubble_rounded;
      case NotificationType.payment:
        return Icons.account_balance_wallet_rounded;
      case NotificationType.system:
        return Icons.info_rounded;
    }
  }

  Color get _color {
    switch (notification.type) {
      case NotificationType.newRequest:
        return AppColors.error;
      case NotificationType.offerAccepted:
        return AppColors.success;
      case NotificationType.chat:
        return AppColors.info;
      case NotificationType.payment:
        return AppColors.primary;
      case NotificationType.system:
        return AppColors.textSecondary;
    }
  }

  String _timeAgo() {
    final diff = DateTime.now().difference(notification.createdAt);
    if (diff.inMinutes < 1) return 'только что';
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин назад';
    if (diff.inHours < 24) return '${diff.inHours} ч назад';
    return '${diff.inDays} дн назад';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null && !notification.isRead) {
          markNotificationRead(uid, notification.id);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: notification.isRead
              ? AppColors.cardBg
              : AppColors.primary.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: notification.isRead
                ? AppColors.border
                : AppColors.primary.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: _color.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, size: 20.r, color: _color),
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelLarge.copyWith(
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8.r,
                          height: 8.r,
                          decoration: BoxDecoration(
                            color: _color,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  5.verticalSpace,
                  Text(notification.body,
                      style: AppTextStyles.bodySmall),
                  5.verticalSpace,
                  Text(_timeAgo(),
                      style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
