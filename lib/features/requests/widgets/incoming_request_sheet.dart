import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/models/assistance_request_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/service_icon_widget.dart';
import '../providers/requests_provider.dart';

class IncomingRequestSheet extends ConsumerStatefulWidget {
  final AssistanceRequest request;
  final VoidCallback onDecline;

  const IncomingRequestSheet({
    super.key,
    required this.request,
    required this.onDecline,
  });

  @override
  ConsumerState<IncomingRequestSheet> createState() =>
      _IncomingRequestSheetState();
}

class _IncomingRequestSheetState
    extends ConsumerState<IncomingRequestSheet>
    with TickerProviderStateMixin {
  static const int _timerSeconds = 30;
  int _remainingSeconds = _timerSeconds;
  Timer? _timer;
  late AnimationController _progressController;

  final _priceCtrl = TextEditingController(text: '50000');
  final _messageCtrl = TextEditingController(
    text: 'Выезжаю! Буду через указанное время.',
  );
  int _arrivalMinutes = 15;
  bool _showOfferForm = false;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _timerSeconds),
    )..forward();

    _startTimer();
    // Vibrate on new request
    HapticFeedback.vibrate();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressController.dispose();
    _priceCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        if (mounted) widget.onDecline();
      } else {
        if (mounted) setState(() => _remainingSeconds--);
      }
    });
  }

  Future<void> _sendOffer() async {
    final profile = ref.read(providerProfileProvider).valueOrNull;
    if (profile == null) return;

    final price = double.tryParse(_priceCtrl.text) ?? 0;

    await ref.read(offerNotifierProvider.notifier).sendOffer(
          request: widget.request,
          provider: profile,
          estimatedPrice: price,
          estimatedArrivalMinutes: _arrivalMinutes,
          message: _messageCtrl.text.trim(),
        );

    if (mounted) {
      final state = ref.read(offerNotifierProvider);
      if (state.isSubmitted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.offerSent)),
        );
      }
    }
  }

  double _getDistance() {
    final profile = ref.read(providerProfileProvider).valueOrNull;
    if (profile?.currentLocation == null) return 0;
    return LocationService.distanceBetween(
      profile!.currentLocation!.lat,
      profile.currentLocation!.lng,
      widget.request.location.lat,
      widget.request.location.lng,
    );
  }

  @override
  Widget build(BuildContext context) {
    final offerState = ref.watch(offerNotifierProvider);
    final distance = _getDistance();

    return DraggableScrollableSheet(
      initialChildSize: _showOfferForm ? 0.85 : 0.6,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(28.r)),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowMedium,
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.zero,
            children: [
              // Handle
              Center(
                child: Container(
                  margin: EdgeInsets.only(top: 12.h),
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with timer
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.notifications_active_rounded,
                                  size: 14.r, color: AppColors.error),
                              6.horizontalSpace,
                              Text(
                                'Новая заявка',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        // Timer
                        _CircularTimer(
                          seconds: _remainingSeconds,
                          total: _timerSeconds,
                          progressController: _progressController,
                        ),
                      ],
                    ),
                    20.verticalSpace,

                    // Service type
                    Row(
                      children: [
                        ServiceIconWidget(
                            serviceType: widget.request.serviceType,
                            size: 52),
                        16.horizontalSpace,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.request.serviceType.label,
                                style: AppTextStyles.headlineMedium,
                              ),
                              6.verticalSpace,
                              Row(
                                children: [
                                  Icon(Icons.location_on_outlined,
                                      size: 14.r,
                                      color: AppColors.textTertiary),
                                  4.horizontalSpace,
                                  Text(
                                    '${distance.toStringAsFixed(1)} км',
                                    style: AppTextStyles.labelMedium
                                        .copyWith(color: AppColors.info),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    20.verticalSpace,

                    // Address
                    _InfoRow(
                      icon: Icons.place_rounded,
                      label: 'Адрес',
                      value: widget.request.location.address,
                    ),
                    12.verticalSpace,

                    // Description
                    if (widget.request.description.isNotEmpty) ...[
                      _InfoRow(
                        icon: Icons.description_outlined,
                        label: 'Описание',
                        value: widget.request.description,
                      ),
                      12.verticalSpace,
                    ],

                    // Offer form
                    if (_showOfferForm) ...[
                      const Divider(),
                      16.verticalSpace,
                      Text('Ваше предложение',
                          style: AppTextStyles.headlineSmall),
                      16.verticalSpace,

                      // Price
                      AppTextField(
                        label: 'Стоимость услуги (сум)',
                        hint: '50000',
                        controller: _priceCtrl,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icon(Icons.payments_outlined,
                            size: 20.r, color: AppColors.textTertiary),
                      ),
                      16.verticalSpace,

                      // Arrival time
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Время прибытия',
                              style: AppTextStyles.labelMedium),
                          8.verticalSpace,
                          Row(
                            children: [10, 15, 20, 30, 45, 60]
                                .map((min) {
                              final isSelected = _arrivalMinutes == min;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(
                                      () => _arrivalMinutes = min),
                                  child: Container(
                                    margin: EdgeInsets.symmetric(
                                        horizontal: 2.w),
                                    padding:
                                        EdgeInsets.symmetric(vertical: 8.h),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.lightBg,
                                      borderRadius:
                                          BorderRadius.circular(8.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      '$min',
                                      style: AppTextStyles.caption.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? AppColors.textOnPrimary
                                            : AppColors.textSecondary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          4.verticalSpace,
                          Text('минут',
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.textTertiary)),
                        ],
                      ),
                      16.verticalSpace,

                      // Message
                      AppTextField(
                        label: 'Сообщение клиенту',
                        hint: 'Выезжаю...',
                        controller: _messageCtrl,
                        maxLines: 2,
                      ),
                      20.verticalSpace,

                      AppButton(
                        text: 'Отправить предложение',
                        onPressed: _sendOffer,
                        isLoading: offerState.isLoading,
                      ),
                      10.verticalSpace,
                      AppButton(
                        text: 'Назад',
                        onPressed: () =>
                            setState(() => _showOfferForm = false),
                        variant: AppButtonVariant.ghost,
                      ),
                    ] else ...[
                      // Accept/Decline buttons
                      20.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: 'Отклонить',
                              onPressed: widget.onDecline,
                              variant: AppButtonVariant.outline,
                            ),
                          ),
                          16.horizontalSpace,
                          Expanded(
                            flex: 2,
                            child: AppButton(
                              text: 'Принять',
                              onPressed: () {
                                _timer?.cancel();
                                setState(() => _showOfferForm = true);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CircularTimer extends StatelessWidget {
  final int seconds;
  final int total;
  final AnimationController progressController;

  const _CircularTimer({
    required this.seconds,
    required this.total,
    required this.progressController,
  });

  @override
  Widget build(BuildContext context) {
    final progress = seconds / total;
    final color = seconds > 10 ? AppColors.success : AppColors.error;

    return SizedBox(
      width: 52.r,
      height: 52.r,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: AppColors.lightBg,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          Text(
            '$seconds',
            style: AppTextStyles.timerText.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18.r, color: AppColors.textTertiary),
        8.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              4.verticalSpace,
              Text(value, style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
