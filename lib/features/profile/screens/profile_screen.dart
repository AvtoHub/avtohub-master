import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routes/app_router.dart';
import '../../../shared/widgets/service_icon_widget.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(providerProfileProvider).valueOrNull;
    final authService = ref.read(authServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.profile, style: AppTextStyles.headlineMedium),
        actions: [
          IconButton(
            icon: Icon(Icons.edit_rounded, size: 22.r),
            onPressed: () => context.push(AppRoutes.editProfile),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        child: Column(
          children: [
            // ── Profile header ─────────────────────────────
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 44.r,
                        backgroundColor: AppColors.lightBg,
                        backgroundImage: profile?.photoUrl != null
                            ? NetworkImage(profile!.photoUrl!)
                            : null,
                        child: profile?.photoUrl == null
                            ? Icon(Icons.person, size: 40.r,
                                color: AppColors.textTertiary)
                            : null,
                      ),
                      if (profile?.isVerified == true)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 24.r,
                            height: 24.r,
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 2),
                            ),
                            child: Icon(Icons.verified,
                                size: 14.r, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                  12.verticalSpace,
                  Text(profile?.name ?? 'Имя не указано',
                      style: AppTextStyles.headlineMedium),
                  6.verticalSpace,
                  Text(profile?.phone ?? '',
                      style: AppTextStyles.bodySmall),
                  12.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star_rounded,
                          size: 16.r, color: AppColors.warning),
                      4.horizontalSpace,
                      Text(
                        '${(profile?.rating ?? 0).toStringAsFixed(1)} (${profile?.reviewCount ?? 0} отзывов)',
                        style: AppTextStyles.labelMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            16.verticalSpace,

            // ── Stats row ──────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value: '${profile?.completedJobs ?? 0}',
                    label: 'Выполнено',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                  ),
                ),
                12.horizontalSpace,
                Expanded(
                  child: _StatCard(
                    value: '${(profile?.totalEarnings ?? 0).toStringAsFixed(0)} сум',
                    label: 'Всего заработано',
                    icon: Icons.payments_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            16.verticalSpace,

            // ── Services ───────────────────────────────────
            _Section(
              title: 'Мои услуги',
              child: Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: profile?.serviceTypes.map((type) {
                      return Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: ServiceIconWidget.colorFor(type)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              ServiceIconWidget.iconFor(type),
                              size: 14.r,
                              color: ServiceIconWidget.colorFor(type),
                            ),
                            6.horizontalSpace,
                            Text(
                              type.label,
                              style: AppTextStyles.caption.copyWith(
                                color: ServiceIconWidget.colorFor(type),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList() ??
                    [
                      Text('Не указаны', style: AppTextStyles.bodySmall)
                    ],
              ),
            ),
            16.verticalSpace,

            // ── Vehicle ────────────────────────────────────
            if (profile?.vehicleInfo != null)
              _Section(
                title: 'Транспорт',
                child: Column(
                  children: [
                    _InfoRow('Марка/Модель',
                        '${profile!.vehicleInfo!.make} ${profile.vehicleInfo!.model}'),
                    _InfoRow('Год', profile.vehicleInfo!.year),
                    _InfoRow('Гос. номер',
                        profile.vehicleInfo!.plateNumber),
                  ],
                ),
              ),
            16.verticalSpace,

            // ── Статус документов ──────────────────────────
            if (profile != null && profile.documents.isNotEmpty)
              _DocumentStatusCard(profile: profile),
            16.verticalSpace,

            // ── Отзывы ─────────────────────────────────────
            _MenuCard(
              items: [
                _MenuItem(
                  icon: Icons.star_rounded,
                  label: 'Мои отзывы (${profile?.reviewCount ?? 0})',
                  onTap: () => context.push('/reviews'),
                ),
              ],
            ),
            16.verticalSpace,

            // ── Menu items ─────────────────────────────────
            _MenuCard(
              items: [
                _MenuItem(
                  icon: Icons.edit_rounded,
                  label: 'Редактировать профиль',
                  onTap: () => context.push(AppRoutes.editProfile),
                ),
                _MenuItem(
                  icon: Icons.support_agent_rounded,
                  label: AppStrings.support,
                  onTap: () => context.push(AppRoutes.support),
                ),
                _MenuItem(
                  icon: Icons.notifications_rounded,
                  label: AppStrings.notifications,
                  onTap: () => context.push(AppRoutes.notifications),
                ),
              ],
            ),
            16.verticalSpace,

            _MenuCard(
              items: [
                _MenuItem(
                  icon: Icons.logout_rounded,
                  label: AppStrings.signOut,
                  color: AppColors.error,
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Выход'),
                        content: const Text('Вы уверены, что хотите выйти?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Отмена'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Выйти',
                                style:
                                    TextStyle(color: AppColors.error)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) authService.signOut();
                  },
                ),
              ],
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24.r, color: color),
          8.verticalSpace,
          Text(
            value,
            style: AppTextStyles.labelLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          4.verticalSpace,
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.headlineSmall),
          12.verticalSpace,
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Expanded(
              child: Text(label, style: AppTextStyles.bodySmall)),
          Text(value, style: AppTextStyles.labelMedium),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final item = entry.value;
          final isLast = entry.key == items.length - 1;
          return Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(20.r),
                onTap: item.onTap,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 16.w, vertical: 14.h),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        size: 22.r,
                        color: item.color ?? AppColors.textSecondary,
                      ),
                      14.horizontalSpace,
                      Expanded(
                        child: Text(
                          item.label,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: item.color,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded,
                          size: 20.r, color: AppColors.textTertiary),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(
                    height: 1,
                    indent: 52.w,
                    color: AppColors.divider),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _DocumentStatusCard extends StatelessWidget {
  final dynamic profile;
  const _DocumentStatusCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final isVerified = profile.isVerified as bool;
    final docCount = (profile.documents as List).length;
    final color = isVerified ? AppColors.success : AppColors.warning;
    final icon = isVerified
        ? Icons.verified_rounded
        : Icons.pending_actions_rounded;
    final label = isVerified
        ? 'Документы верифицированы'
        : 'Документы на проверке';
    final sub = isVerified
        ? '$docCount документ(а) принято'
        : '$docCount документ(а) отправлено — ожидайте подтверждения';

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20.r, color: color),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: AppTextStyles.labelMedium
                        .copyWith(color: color)),
                3.verticalSpace,
                Text(sub, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });
}
