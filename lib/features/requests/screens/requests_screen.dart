import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routes/app_router.dart';
import '../../../core/models/assistance_request_model.dart';
import '../../../shared/widgets/service_icon_widget.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/requests_provider.dart';
import '../widgets/incoming_request_sheet.dart';

class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key});

  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends ConsumerState<RequestsScreen> {
  final Set<String> _dismissedRequests = {};
  final Set<String> _shownRequests = {};

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isOnlineProvider);
    final requestsAsync = ref.watch(incomingRequestsProvider);
    final activeJob = ref.watch(activeJobProvider).valueOrNull;

    // Show bottom sheet for new requests
    ref.listen(incomingRequestsProvider, (prev, next) {
      final requests = next.valueOrNull ?? [];
      for (final req in requests) {
        if (!_shownRequests.contains(req.id) &&
            !_dismissedRequests.contains(req.id)) {
          _shownRequests.add(req.id);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _showRequestSheet(req);
          });
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.incomingRequests,
            style: AppTextStyles.headlineMedium),
        actions: [
          // Online indicator
          Container(
            margin: EdgeInsets.only(right: 16.w),
            padding:
                EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: isOnline
                  ? AppColors.primary.withValues(alpha: 0.15)
                  : AppColors.lightBg,
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(
                color: isOnline ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6.r,
                  height: 6.r,
                  decoration: BoxDecoration(
                    color: isOnline ? AppColors.success : AppColors.offline,
                    shape: BoxShape.circle,
                  ),
                ),
                6.horizontalSpace,
                Text(
                  isOnline ? AppStrings.online : AppStrings.offline,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isOnline
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Active job banner
          if (activeJob != null)
            GestureDetector(
              onTap: () => context.push(AppRoutes.activeJob),
              child: Container(
                margin: EdgeInsets.symmetric(
                    horizontal: 20.w, vertical: 8.h),
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.work_rounded,
                        size: 20.r, color: AppColors.textOnPrimary),
                    10.horizontalSpace,
                    Text(AppStrings.activeJobTitle,
                        style: AppTextStyles.labelLarge
                            .copyWith(color: AppColors.textOnPrimary)),
                    const Spacer(),
                    Icon(Icons.arrow_forward_ios_rounded,
                        size: 14.r, color: AppColors.textOnPrimary),
                  ],
                ),
              ),
            ),

          // Main content
          Expanded(
            child: !isOnline
                ? _buildOfflineState()
                : requestsAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary),
                      ),
                    ),
                    error: (e, _) => Center(
                      child: Text(AppStrings.errorLoadingData,
                          style: AppTextStyles.bodyMedium),
                    ),
                    data: (requests) {
                      final visible = requests
                          .where((r) => !_dismissedRequests.contains(r.id))
                          .toList();
                      if (visible.isEmpty) {
                        return _buildEmptyState();
                      }
                      return ListView.builder(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.w, vertical: 12.h),
                        itemCount: visible.length,
                        itemBuilder: (ctx, i) {
                          final req = visible[i];
                          return _RequestCard(
                            request: req,
                            onTap: () => _showRequestSheet(req),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showRequestSheet(AssistanceRequest request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => IncomingRequestSheet(
        request: request,
        onDecline: () {
          setState(() => _dismissedRequests.add(request.id));
          context.pop();
        },
      ),
    );
  }

  Widget _buildOfflineState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              decoration: BoxDecoration(
                color: AppColors.lightBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.wifi_off_rounded,
                  size: 40.r, color: AppColors.textTertiary),
            ),
            24.verticalSpace,
            Text(AppStrings.youOffline, style: AppTextStyles.headlineMedium),
            12.verticalSpace,
            Text(
              AppStrings.goOnlinePrompt,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_rounded,
                  size: 40.r, color: AppColors.primary),
            ),
            24.verticalSpace,
            Text(AppStrings.noIncomingRequests,
                style: AppTextStyles.headlineMedium),
            12.verticalSpace,
            Text(
              AppStrings.newRequestsNearby,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final AssistanceRequest request;
  final VoidCallback onTap;

  const _RequestCard({required this.request, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ServiceIconWidget(serviceType: request.serviceType, size: 44),
                12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(request.serviceType.label,
                          style: AppTextStyles.labelLarge),
                      4.verticalSpace,
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded,
                              size: 12.r,
                              color: AppColors.textTertiary),
                          4.horizontalSpace,
                          Text(
                            _timeAgo(request.createdAt),
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Text(
                    AppStrings.openRequest,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textOnPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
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
                    request.location.address,
                    style: AppTextStyles.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (request.description.isNotEmpty) ...[
              8.verticalSpace,
              Text(
                request.description,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'только что';
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин назад';
    return '${diff.inHours} ч назад';
  }
}
