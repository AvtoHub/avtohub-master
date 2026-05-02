import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../core/models/assistance_request_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/models/earnings_model.dart';
import '../../../shared/widgets/service_icon_widget.dart';
import '../../../shared/widgets/status_badge.dart';

class JobDetailScreen extends ConsumerWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Детали заявки', style: AppTextStyles.headlineMedium),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('service_requests')
            .doc(jobId)
            .get(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            );
          }
          if (!snap.hasData || !snap.data!.exists) {
            return const Center(child: Text('Заявка не найдена'));
          }

          final job = AssistanceRequest.fromFirestore(snap.data!);
          final fmt = DateFormat('dd.MM.yyyy HH:mm');

          return SingleChildScrollView(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    ServiceIconWidget(serviceType: job.serviceType, size: 56),
                    16.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(job.serviceType.label,
                              style: AppTextStyles.headlineMedium),
                          8.verticalSpace,
                          StatusBadge(status: job.status),
                        ],
                      ),
                    ),
                    if (job.estimatedPrice != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Заработок', style: AppTextStyles.caption),
                          Text(
                            '${(job.estimatedPrice! * kProviderRate).toStringAsFixed(0)} сум',
                            style: AppTextStyles.moneyMedium
                                .copyWith(color: AppColors.success),
                          ),
                        ],
                      ),
                  ],
                ),
                24.verticalSpace,

                // Info cards
                _InfoCard(
                  title: 'Информация о заявке',
                  rows: [
                    ('Создана', fmt.format(job.createdAt)),
                    ('Завершена', fmt.format(job.updatedAt)),
                    ('Адрес клиента', job.location.address),
                    if (job.description.isNotEmpty)
                      ('Описание', job.description),
                    if (job.cancelReason != null)
                      ('Причина отмены', job.cancelReason!),
                  ],
                ),

                if (job.estimatedPrice != null) ...[
                  16.verticalSpace,
                  _InfoCard(
                    title: 'Расчёт',
                    rows: [
                      ('Стоимость услуги',
                          '${job.estimatedPrice!.toStringAsFixed(0)} сум'),
                      ('Комиссия (15%)',
                          '-${(job.estimatedPrice! * kCommissionRate).toStringAsFixed(0)} сум'),
                      ('Ваш заработок',
                          '${(job.estimatedPrice! * kProviderRate).toStringAsFixed(0)} сум'),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<(String, String)> rows;

  const _InfoCard({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.headlineSmall),
          12.verticalSpace,
          ...rows.map((row) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(row.$1,
                          style: AppTextStyles.bodySmall),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        row.$2,
                        style: AppTextStyles.labelMedium,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
