import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routes/app_router.dart';
import '../../../shared/widgets/service_icon_widget.dart';
import '../../../shared/widgets/status_badge.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _isTogglingOnline = false;
  DateTime? _toggleProtectedUntil;

  Future<void> _toggleOnline(bool value) async {
    // Protect local state for 4s — Firestore stream may lag behind the write
    _toggleProtectedUntil =
        DateTime.now().add(const Duration(seconds: 4));
    setState(() => _isTogglingOnline = true);
    try {
      await ref.read(onlineToggleProvider)(value);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.errorToggleOnline)),
        );
      }
    } finally {
      if (mounted) setState(() => _isTogglingOnline = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(providerProfileProvider).valueOrNull;
    final isOnline = ref.watch(isOnlineProvider);
    final activeJob = ref.watch(activeJobProvider).valueOrNull;
    final recentJobs = ref.watch(recentJobsProvider).valueOrNull ?? [];
    final todayEarnings = ref.watch(todayEarningsProvider).valueOrNull ?? 0;
    final monthEarnings = ref.watch(monthEarningsProvider).valueOrNull ?? 0;

    // Sync online state from profile — but not right after user toggled
    // (Firestore stream lags behind the write, causing a false rollback)
    final isProtected = _toggleProtectedUntil != null &&
        DateTime.now().isBefore(_toggleProtectedUntil!);
    if (profile != null &&
        profile.isOnline != isOnline &&
        !_isTogglingOnline &&
        !isProtected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(isOnlineProvider.notifier).state = profile.isOnline;
        }
      });
    }

    final formatter = NumberFormat.currency(
      locale: 'ru_RU',
      symbol: 'сум',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: CustomScrollView(
        slivers: [
          // ── App bar ──────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            backgroundColor: AppColors.darkBg,
            expandedHeight: 0,
            toolbarHeight: 64.h,
            elevation: 0,
            scrolledUnderElevation: 0,
            flexibleSpace: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.profile),
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.lightBg,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: profile?.photoUrl != null
                            ? Image.network(profile!.photoUrl!, fit: BoxFit.cover)
                            : Icon(Icons.person_rounded,
                                size: 20.r, color: AppColors.textTertiary),
                      ),
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Привет, ${profile?.name.isNotEmpty == true ? profile!.name.split(' ').first : 'Мастер'}!',
                          style: AppTextStyles.labelLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        2.verticalSpace,
                        Row(
                          children: [
                            Container(
                              width: 6.r,
                              height: 6.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isOnline
                                    ? AppColors.success
                                    : AppColors.textTertiary,
                              ),
                            ),
                            4.horizontalSpace,
                            Text(
                              isOnline ? 'В сети' : 'Не в сети',
                              style: AppTextStyles.caption.copyWith(
                                color: isOnline
                                    ? AppColors.success
                                    : AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Notifications bell
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.notifications),
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(Icons.notifications_outlined,
                          size: 20.r, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Online toggle card ──────────────────────────
                  _OnlineToggleCard(
                    isOnline: isOnline,
                    isLoading: _isTogglingOnline,
                    onToggle: _toggleOnline,
                  ),
                  20.verticalSpace,

                  // ── Active job banner ───────────────────────────
                  if (activeJob != null) ...[
                    GestureDetector(
                      onTap: () => context.push(AppRoutes.activeJob),
                      child: Container(
                        padding: EdgeInsets.all(16.r),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.accent,
                              AppColors.accent.withValues(alpha: 0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10.r),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(Icons.work_rounded,
                                  size: 24.r, color: Colors.white),
                            ),
                            12.horizontalSpace,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.activeJob,
                                    style: AppTextStyles.labelLarge
                                        .copyWith(color: Colors.white),
                                  ),
                                  Text(
                                    activeJob.serviceType.label,
                                    style: AppTextStyles.bodySmall.copyWith(
                                        color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios_rounded,
                                size: 16.r, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                    20.verticalSpace,
                  ],

                  // ── Stats grid ──────────────────────────────────
                  Text(AppStrings.statisticsTitle, style: AppTextStyles.headlineSmall),
                  12.verticalSpace,
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: 1.25,
                    children: [
                      _StatsCard(
                        title: AppStrings.todayEarnings,
                        value: formatter.format(todayEarnings),
                        icon: Icons.today_rounded,
                        color: AppColors.success,
                      ),
                      _StatsCard(
                        title: AppStrings.monthEarnings,
                        value: formatter.format(monthEarnings),
                        icon: Icons.calendar_month_rounded,
                        color: AppColors.primary,
                      ),
                      _StatsCard(
                        title: AppStrings.completedJobs,
                        value: '${profile?.completedJobs ?? 0}',
                        icon: Icons.check_circle_rounded,
                        color: AppColors.accent,
                      ),
                      _StatsCard(
                        title: AppStrings.rating,
                        value: '${(profile?.rating ?? 0).toStringAsFixed(1)}',
                        icon: Icons.star_rounded,
                        color: AppColors.warning,
                        subtitle: '${profile?.reviewCount ?? 0} отзывов',
                      ),
                    ],
                  ),
                  24.verticalSpace,

                  // ── Recent jobs ─────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppStrings.recentJobs,
                          style: AppTextStyles.headlineSmall),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.history),
                        child: Text(AppStrings.allLabel,
                            style: AppTextStyles.labelMedium
                                .copyWith(color: AppColors.primary)),
                      ),
                    ],
                  ),
                  8.verticalSpace,

                  if (recentJobs.isEmpty)
                    Container(
                      padding: EdgeInsets.all(24.r),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.inbox_rounded,
                                size: 36.r, color: AppColors.textTertiary),
                            8.verticalSpace,
                            Text(AppStrings.noRecentJobs,
                                style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ),
                    )
                  else
                    ...recentJobs.map((job) => _RecentJobCard(job: job)),

                  32.verticalSpace,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnlineToggleCard extends StatelessWidget {
  final bool isOnline;
  final bool isLoading;
  final void Function(bool) onToggle;

  const _OnlineToggleCard({
    required this.isOnline,
    required this.isLoading,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      decoration: BoxDecoration(
        gradient: isOnline
            ? LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [AppColors.cardDark, const Color(0xFF1F2937)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: isOnline
                ? AppColors.primary.withValues(alpha: 0.35)
                : Colors.black.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
              size: 22.r,
              color: Colors.white,
            ),
          ),
          14.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOnline ? AppStrings.online : AppStrings.offline,
                  style: AppTextStyles.headlineLarge.copyWith(
                    color: Colors.white,
                  ),
                ),
                3.verticalSpace,
                Text(
                  isOnline
                      ? AppStrings.onlineReceivingRequests
                      : AppStrings.offlineGoOnline,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          isLoading
              ? SizedBox(
                  width: 48.r,
                  height: 28.r,
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      backgroundColor: Colors.white30,
                      color: Colors.white,
                    ),
                  ),
                )
              : Switch.adaptive(
                  value: isOnline,
                  onChanged: onToggle,
                  activeThumbColor: Colors.white,
                  activeTrackColor: Colors.white.withValues(alpha: 0.3),
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const _StatsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, size: 17.r, color: color),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.headlineMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null) ...[
            2.verticalSpace,
            Text(
              subtitle!,
              style: AppTextStyles.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          2.verticalSpace,
          Text(
            title,
            style: AppTextStyles.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _RecentJobCard extends StatelessWidget {
  final dynamic job;
  const _RecentJobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          ServiceIconWidget(serviceType: job.serviceType, size: 40),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.serviceType.label, style: AppTextStyles.labelLarge),
                4.verticalSpace,
                Text(
                  job.location.address,
                  style: AppTextStyles.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(status: job.status),
              6.verticalSpace,
              if (job.estimatedPrice != null)
                Text(
                  '${job.estimatedPrice!.toStringAsFixed(0)} сум',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.success),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
