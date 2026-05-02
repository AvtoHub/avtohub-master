import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/models/assistance_request_model.dart';
import '../../../core/models/provider_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/models/earnings_model.dart';
import '../../../shared/widgets/service_icon_widget.dart';
import '../../../shared/widgets/status_badge.dart';

final historyProvider = StreamProvider<List<AssistanceRequest>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('service_requests')
      .where('selectedProviderId', isEqualTo: uid)
      .where('status', whereIn: ['completed', 'cancelled'])
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((snap) =>
          snap.docs.map(AssistanceRequest.fromFirestore).toList());
});

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String? _selectedStatus;
  ServiceType? _selectedService;

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.history,
            style: AppTextStyles.headlineMedium),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list_rounded, size: 24.r),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: historyAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            valueColor:
                AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (requests) {
          var filtered = requests;
          if (_selectedStatus != null) {
            filtered = filtered
                .where((r) => r.status.value == _selectedStatus)
                .toList();
          }
          if (_selectedService != null) {
            filtered = filtered
                .where((r) => r.serviceType == _selectedService)
                .toList();
          }

          if (filtered.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history_rounded,
                      size: 56.r, color: AppColors.textTertiary),
                  16.verticalSpace,
                  Text(AppStrings.noHistory,
                      style: AppTextStyles.headlineMedium),
                ],
              ),
            );
          }

          return ListView.builder(
            padding:
                EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            itemCount: filtered.length,
            itemBuilder: (ctx, i) {
              final job = filtered[i];
              return _HistoryCard(job: job);
            },
          );
        },
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r,
                20.r + MediaQuery.viewInsetsOf(ctx).bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(AppStrings.filter,
                  style: AppTextStyles.headlineSmall),
              16.verticalSpace,
              Text('Статус', style: AppTextStyles.labelMedium),
              8.verticalSpace,
              Wrap(
                spacing: 8.w,
                children: [
                  null,
                  'completed',
                  'cancelled',
                ].map((s) {
                  final label = s == null
                      ? 'Все'
                      : s == 'completed'
                          ? 'Завершённые'
                          : 'Отменённые';
                  return ChoiceChip(
                    label: Text(label),
                    selected: _selectedStatus == s,
                    onSelected: (_) {
                      setSheetState(
                          () => setState(() => _selectedStatus = s));
                    },
                  );
                }).toList(),
              ),
              16.verticalSpace,
              Text('Тип услуги', style: AppTextStyles.labelMedium),
              8.verticalSpace,
              Wrap(
                spacing: 8.w,
                children: [
                  ...ServiceType.values.map((type) => ChoiceChip(
                        label: Text(type.label),
                        selected: _selectedService == type,
                        onSelected: (_) {
                          setSheetState(() =>
                              setState(() => _selectedService =
                                  _selectedService == type
                                      ? null
                                      : type));
                        },
                      )),
                ],
              ),
              24.verticalSpace,
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final AssistanceRequest job;

  const _HistoryCard({required this.job});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd.MM.yyyy HH:mm');

    return GestureDetector(
      onTap: () => context.push('/history/${job.id}'),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              children: [
                ServiceIconWidget(serviceType: job.serviceType, size: 44),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.serviceType.label,
                          style: AppTextStyles.labelLarge),
                      4.verticalSpace,
                      Text(
                        fmt.format(job.createdAt),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: job.status),
              ],
            ),
            12.verticalSpace,
            Row(
              children: [
                Icon(Icons.place_outlined,
                    size: 14.r, color: AppColors.textTertiary),
                6.horizontalSpace,
                Expanded(
                  child: Text(
                    job.location.address,
                    style: AppTextStyles.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (job.estimatedPrice != null) ...[
                  const Spacer(),
                  Text(
                    '${(job.estimatedPrice! * kProviderRate).toStringAsFixed(0)} сум',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.success),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
