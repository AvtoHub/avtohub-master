import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/models/assistance_request_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/models/earnings_model.dart';
import '../../../shared/widgets/service_icon_widget.dart';

final earningsDataProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return {};

  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final startOfYear = DateTime(now.year, 1, 1);

  final snap = await FirebaseFirestore.instance
      .collection('service_requests')
      .where('selectedProviderId', isEqualTo: uid)
      .where('status', isEqualTo: 'completed')
      .where('updatedAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfYear))
      .orderBy('updatedAt', descending: true)
      .get();

  final requests =
      snap.docs.map(AssistanceRequest.fromFirestore).toList();

  double monthTotal = 0;
  double yearTotal = 0;

  // Group by day for chart (last 7 days)
  final Map<String, double> dailyEarnings = {};
  for (int i = 6; i >= 0; i--) {
    final day = now.subtract(Duration(days: i));
    final key =
        '${day.day.toString().padLeft(2, '0')}.${day.month.toString().padLeft(2, '0')}';
    dailyEarnings[key] = 0;
  }

  for (final req in requests) {
    final price = (req.estimatedPrice ?? 0) * kProviderRate;
    yearTotal += price;
    if (req.updatedAt.isAfter(startOfMonth)) monthTotal += price;

    final dayKey =
        '${req.updatedAt.day.toString().padLeft(2, '0')}.${req.updatedAt.month.toString().padLeft(2, '0')}';
    if (dailyEarnings.containsKey(dayKey)) {
      dailyEarnings[dayKey] = (dailyEarnings[dayKey] ?? 0) + price;
    }
  }

  return {
    'monthTotal': monthTotal,
    'yearTotal': yearTotal,
    'dailyEarnings': dailyEarnings,
    'requests': requests.take(10).toList(),
    'totalJobs': requests.length,
  };
});

class EarningsScreen extends ConsumerWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(providerProfileProvider).valueOrNull;
    final earningsAsync = ref.watch(earningsDataProvider);
    final formatter = NumberFormat.currency(
      locale: 'ru_RU',
      symbol: 'сум',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.earnings, style: AppTextStyles.headlineMedium),
      ),
      body: earningsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            valueColor:
                AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (data) {
          final monthTotal = data['monthTotal'] as double? ?? 0;
          final yearTotal = data['yearTotal'] as double? ?? 0;
          final dailyEarnings =
              data['dailyEarnings'] as Map<String, double>? ?? {};
          final requests =
              data['requests'] as List<AssistanceRequest>? ?? [];

          final maxEarning = dailyEarnings.values.isEmpty
              ? 1.0
              : dailyEarnings.values
                  .reduce((a, b) => a > b ? a : b)
                  .clamp(1.0, double.infinity);

          return SingleChildScrollView(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary cards
                Row(
                  children: [
                    Expanded(
                      child: _EarningsCard(
                        title: AppStrings.monthEarnings,
                        value: formatter.format(monthTotal),
                        icon: Icons.calendar_month_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: _EarningsCard(
                        title: 'За год',
                        value: formatter.format(yearTotal),
                        icon: Icons.bar_chart_rounded,
                        color: AppColors.info,
                      ),
                    ),
                  ],
                ),
                20.verticalSpace,

                // Balance card
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.totalEarnings,
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: Colors.white70),
                            ),
                            8.verticalSpace,
                            Text(
                              formatter.format(
                                  profile?.totalEarnings ?? 0),
                              style: AppTextStyles.moneyLarge
                                  .copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 10.h),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          'Вывести',
                          style: AppTextStyles.labelMedium
                              .copyWith(color: AppColors.textOnPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
                24.verticalSpace,

                // Chart
                Text('Доходы за 7 дней',
                    style: AppTextStyles.headlineSmall),
                16.verticalSpace,
                Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SizedBox(
                    height: 140.h,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: dailyEarnings.entries.map((entry) {
                        final ratio = entry.value / maxEarning;
                        return Expanded(
                          child: Padding(
                            padding:
                                EdgeInsets.symmetric(horizontal: 3.w),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (entry.value > 0)
                                  Text(
                                    '${(entry.value / 1000).toStringAsFixed(0)}к',
                                    style: AppTextStyles.caption
                                        .copyWith(fontSize: 8.sp),
                                    textAlign: TextAlign.center,
                                  ),
                                4.verticalSpace,
                                AnimatedContainer(
                                  duration:
                                      const Duration(milliseconds: 600),
                                  height: ratio * 100.h,
                                  decoration: BoxDecoration(
                                    color: entry.value > 0
                                        ? AppColors.primary
                                        : AppColors.lightBg,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(6.r),
                                    ),
                                  ),
                                ),
                                6.verticalSpace,
                                Text(
                                  entry.key,
                                  style: AppTextStyles.caption
                                      .copyWith(fontSize: 9.sp),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                24.verticalSpace,

                // Commission info
                Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 20.r, color: AppColors.info),
                      12.horizontalSpace,
                      Expanded(
                        child: Text(
                          '${AppStrings.commission}: 15% от каждой заявки. Вы получаете 85%.',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.info),
                        ),
                      ),
                    ],
                  ),
                ),
                24.verticalSpace,

                // Recent transactions
                Text(AppStrings.transactions,
                    style: AppTextStyles.headlineSmall),
                12.verticalSpace,

                if (requests.isEmpty)
                  Center(
                    child: Text(AppStrings.noTransactions,
                        style: AppTextStyles.bodySmall),
                  )
                else
                  ...requests.map((req) => _TransactionCard(
                        request: req,
                        formatter: formatter,
                      )),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EarningsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _EarningsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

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
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, size: 18.r, color: color),
          ),
          12.verticalSpace,
          Text(value,
              style: AppTextStyles.headlineSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          4.verticalSpace,
          Text(title, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final AssistanceRequest request;
  final NumberFormat formatter;

  const _TransactionCard({required this.request, required this.formatter});

  @override
  Widget build(BuildContext context) {
    final net = (request.estimatedPrice ?? 0) * kProviderRate;
    final fmt = DateFormat('dd.MM HH:mm');

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ServiceIconWidget(serviceType: request.serviceType, size: 36),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(request.serviceType.label,
                    style: AppTextStyles.labelMedium),
                4.verticalSpace,
                Text(fmt.format(request.updatedAt),
                    style: AppTextStyles.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+${formatter.format(net)}',
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.success),
              ),
              Text(
                '-${formatter.format(request.estimatedPrice! * kCommissionRate)} ком.',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
