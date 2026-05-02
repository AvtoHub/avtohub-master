import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/models/assistance_request_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routes/app_router.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/service_icon_widget.dart';
import '../../dashboard/providers/dashboard_provider.dart';

class ActiveJobScreen extends ConsumerStatefulWidget {
  const ActiveJobScreen({super.key});

  @override
  ConsumerState<ActiveJobScreen> createState() => _ActiveJobScreenState();
}

class _ActiveJobScreenState extends ConsumerState<ActiveJobScreen> {
  final _mapController = MapController();
  bool _isUpdatingStatus = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(
      AssistanceRequest job, RequestStatus newStatus) async {
    setState(() => _isUpdatingStatus = true);
    try {
      final updateData = <String, dynamic>{
        'status': newStatus.value,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (newStatus == RequestStatus.arrived) {
        updateData['arrivedAt'] = FieldValue.serverTimestamp();
      } else if (newStatus == RequestStatus.inProgress) {
        updateData['startedAt'] = FieldValue.serverTimestamp();
      } else if (newStatus == RequestStatus.completed) {
        updateData['completedAt'] = FieldValue.serverTimestamp();
        // Update provider stats
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null) {
          await FirebaseFirestore.instance
              .collection('providers')
              .doc(uid)
              .update({
            'completedJobs': FieldValue.increment(1),
            'totalEarnings':
                FieldValue.increment(job.estimatedPrice ?? 0),
          });
          // Sync stats to users collection for client app
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .set({
            'completedJobs': FieldValue.increment(1),
          }, SetOptions(merge: true));
        }
      }

      await FirebaseFirestore.instance
          .collection('service_requests')
          .doc(job.id)
          .update(updateData);

      if (newStatus == RequestStatus.completed && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Заявка успешно завершена!')),
        );
        context.go(AppRoutes.dashboard);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdatingStatus = false);
    }
  }

  Future<void> _cancelJob(AssistanceRequest job) async {
    final reason = await _showCancelDialog();
    if (reason == null) return;

    setState(() => _isUpdatingStatus = true);
    try {
      await FirebaseFirestore.instance
          .collection('service_requests')
          .doc(job.id)
          .update({
        'status': RequestStatus.cancelled.value,
        'cancelReason': reason,
        'updatedAt': FieldValue.serverTimestamp(),
        'providerId': null,
      });
      if (mounted) context.go(AppRoutes.dashboard);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdatingStatus = false);
    }
  }

  Future<String?> _showCancelDialog() async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Причина отмены'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.cancelWarning,
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.warning),
            ),
            16.verticalSpace,
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(
                hintText: 'Укажите причину...',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(context, ctrl.text.trim()),
            child: const Text(
              'Подтвердить',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(activeJobProvider).valueOrNull;
    final profile = ref.watch(providerProfileProvider).valueOrNull;

    if (job == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Активная заявка')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.work_off_outlined,
                  size: 56.r, color: AppColors.textTertiary),
              16.verticalSpace,
              Text('Нет активной заявки',
                  style: AppTextStyles.headlineMedium),
              16.verticalSpace,
              AppButton(
                text: 'На главную',
                onPressed: () => context.go(AppRoutes.dashboard),
                variant: AppButtonVariant.outline,
                isFullWidth: false,
              ),
            ],
          ),
        ),
      );
    }

    final clientLat = job.location.lat;
    final clientLng = job.location.lng;
    final providerLat = profile?.currentLocation?.lat ?? clientLat;
    final providerLng = profile?.currentLocation?.lng ?? clientLng;

    return Scaffold(
      body: Stack(
        children: [
          // ── Map ─────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(
                (clientLat + providerLat) / 2,
                (clientLng + providerLng) / 2,
              ),
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'uz.avtohub.provider',
              ),
              // Route line
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [
                      LatLng(providerLat, providerLng),
                      LatLng(clientLat, clientLng),
                    ],
                    color: AppColors.routeLine,
                    strokeWidth: 4.0,
                  ),
                ],
              ),
              // Markers
              MarkerLayer(
                markers: [
                  // Provider
                  Marker(
                    point: LatLng(providerLat, providerLng),
                    width: 40.r,
                    height: 40.r,
                    child: _ProviderMarker(),
                  ),
                  // Client
                  Marker(
                    point: LatLng(clientLat, clientLng),
                    width: 40.r,
                    height: 40.r,
                    child: _ClientMarker(),
                  ),
                ],
              ),
            ],
          ),

          // ── Top bar ─────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: 16.w, vertical: 8.h),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadowMedium,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Icon(Icons.arrow_back_ios_rounded,
                            size: 18.r),
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 10.h),
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          borderRadius: BorderRadius.circular(100.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadowMedium,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            ServiceIconWidget(
                                serviceType: job.serviceType,
                                size: 24),
                            10.horizontalSpace,
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(job.serviceType.label,
                                      style: AppTextStyles.labelLarge),
                                  Text(
                                    job.status.label,
                                    style: AppTextStyles.caption
                                        .copyWith(
                                            color: AppColors.primary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom panel ─────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(28.r)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowMedium,
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(20.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Client info
                      Row(
                        children: [
                          Container(
                            width: 48.r,
                            height: 48.r,
                            decoration: BoxDecoration(
                              color: AppColors.lightBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.person_rounded,
                                size: 24.r,
                                color: AppColors.textSecondary),
                          ),
                          12.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job.clientName ?? 'Клиент',
                                  style: AppTextStyles.labelLarge,
                                ),
                                Text(
                                  job.location.address,
                                  style: AppTextStyles.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Call button
                          if (job.clientPhone != null)
                            IconButton(
                              onPressed: () => _callClient(
                                  job.clientPhone!),
                              icon: Container(
                                width: 40.r,
                                height: 40.r,
                                decoration: BoxDecoration(
                                  color: AppColors.success
                                      .withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.phone_rounded,
                                    size: 20.r,
                                    color: AppColors.success),
                              ),
                            ),
                          // Chat button
                          if (job.chatId != null)
                            IconButton(
                              onPressed: () => context.push(
                                '/chat/${job.chatId}',
                                extra: {'requestId': job.id},
                              ),
                              icon: Container(
                                width: 40.r,
                                height: 40.r,
                                decoration: BoxDecoration(
                                  color: AppColors.info
                                      .withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.chat_rounded,
                                    size: 20.r, color: AppColors.info),
                              ),
                            ),
                        ],
                      ),
                      16.verticalSpace,

                      // Status buttons (Yandex Taxi style)
                      _StatusBar(
                        currentStatus: job.status,
                        isLoading: _isUpdatingStatus,
                        onStatusChange: (newStatus) =>
                            _updateStatus(job, newStatus),
                      ),
                      12.verticalSpace,

                      // Cancel button
                      AppButton(
                        text: AppStrings.cancelJob,
                        onPressed: () => _cancelJob(job),
                        variant: AppButtonVariant.ghost,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _callClient(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _StatusBar extends StatelessWidget {
  final RequestStatus currentStatus;
  final bool isLoading;
  final void Function(RequestStatus) onStatusChange;

  const _StatusBar({
    required this.currentStatus,
    required this.isLoading,
    required this.onStatusChange,
  });

  static const _steps = [
    (RequestStatus.dispatched, 'Выехал', Icons.directions_car_rounded),
    (RequestStatus.arrived, 'Прибыл', Icons.location_on_rounded),
    (RequestStatus.inProgress, 'Начал', Icons.build_rounded),
    (RequestStatus.completed, 'Завершил', Icons.check_circle_rounded),
  ];

  RequestStatus? get _nextStatus {
    switch (currentStatus) {
      case RequestStatus.selected:
      case RequestStatus.dispatched:
        return RequestStatus.arrived;
      case RequestStatus.arrived:
        return RequestStatus.inProgress;
      case RequestStatus.inProgress:
        return RequestStatus.completed;
      default:
        return null;
    }
  }

  String get _nextLabel {
    switch (_nextStatus) {
      case RequestStatus.arrived:
        return 'Прибыл на место';
      case RequestStatus.inProgress:
        return 'Начать работу';
      case RequestStatus.completed:
        return 'Завершить заявку';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Progress indicator
    final stepIndex = _getStepIndex(currentStatus);

    return Column(
      children: [
        // Step indicators
        Row(
          children: _steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            final isCompleted = index < stepIndex;
            final isCurrent = index == stepIndex;

            return Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 32.r,
                          height: 32.r,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? AppColors.success
                                : isCurrent
                                    ? AppColors.primary
                                    : AppColors.lightBg,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCompleted
                                  ? AppColors.success
                                  : isCurrent
                                      ? AppColors.primary
                                      : AppColors.border,
                            ),
                          ),
                          child: Icon(
                            isCompleted
                                ? Icons.check_rounded
                                : step.$3,
                            size: 16.r,
                            color: isCompleted || isCurrent
                                ? AppColors.textOnPrimary
                                : AppColors.textTertiary,
                          ),
                        ),
                        4.verticalSpace,
                        Text(
                          step.$2,
                          style: AppTextStyles.caption.copyWith(
                            color: isCompleted || isCurrent
                                ? AppColors.textPrimary
                                : AppColors.textTertiary,
                            fontWeight: isCurrent
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  if (index < _steps.length - 1)
                    Expanded(
                      child: Container(
                        height: 2.h,
                        color: index < stepIndex
                            ? AppColors.success
                            : AppColors.border,
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        ),

        if (_nextStatus != null) ...[
          16.verticalSpace,
          AppButton(
            text: _nextLabel,
            onPressed: isLoading ? null : () => onStatusChange(_nextStatus!),
            isLoading: isLoading,
          ),
        ],
      ],
    );
  }

  int _getStepIndex(RequestStatus status) {
    switch (status) {
      case RequestStatus.selected:
        return 0;
      case RequestStatus.dispatched:
      case RequestStatus.enRoute:
        return 1;
      case RequestStatus.arrived:
        return 2;
      case RequestStatus.inProgress:
        return 3;
      case RequestStatus.completed:
        return 4;
      default:
        return 0;
    }
  }
}

class _ProviderMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.providerMarker,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.providerMarker.withValues(alpha: 0.4),
            blurRadius: 8,
          ),
        ],
      ),
      child: const Icon(Icons.build_rounded, color: Colors.white, size: 18),
    );
  }
}

class _ClientMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.clientMarker,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.clientMarker.withValues(alpha: 0.4),
            blurRadius: 8,
          ),
        ],
      ),
      child: const Icon(Icons.directions_car_rounded,
          color: Colors.white, size: 18),
    );
  }
}
