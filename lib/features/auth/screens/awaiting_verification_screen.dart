import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';

class AwaitingVerificationScreen extends ConsumerWidget {
  const AwaitingVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(providerProfileProvider).valueOrNull;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            children: [
              const Spacer(),
              // Illustration
              Container(
                width: 120.r,
                height: 120.r,
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.verified_user_outlined,
                  size: 60.r,
                  color: AppColors.warning,
                ),
              ),
              32.verticalSpace,
              Text(
                AppStrings.awaitingVerification,
                style: AppTextStyles.displaySmall,
                textAlign: TextAlign.center,
              ),
              16.verticalSpace,
              Text(
                AppStrings.awaitingVerificationDesc,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              32.verticalSpace,

              // Profile info card
              if (profile != null) ...[
                Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.lightBg,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24.r,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                        backgroundImage: profile.photoUrl != null
                            ? NetworkImage(profile.photoUrl!)
                            : null,
                        child: profile.photoUrl == null
                            ? Icon(Icons.person, size: 24.r,
                                color: AppColors.textPrimary)
                            : null,
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(profile.name,
                                style: AppTextStyles.labelLarge),
                            4.verticalSpace,
                            Text(profile.phone,
                                style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          'Проверяется',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                24.verticalSpace,
              ],

              // Steps
              _buildStep(
                icon: Icons.assignment_turned_in_outlined,
                title: 'Документы отправлены',
                subtitle: 'Ваши данные переданы на проверку',
                color: AppColors.success,
                isCompleted: true,
              ),
              12.verticalSpace,
              _buildStep(
                icon: Icons.manage_search_rounded,
                title: 'Проверка администратором',
                subtitle: 'Обычно занимает 24-48 часов',
                color: AppColors.warning,
                isCompleted: false,
              ),
              12.verticalSpace,
              _buildStep(
                icon: Icons.work_outline_rounded,
                title: 'Начало работы',
                subtitle: 'Вы сможете принимать заявки',
                color: AppColors.textTertiary,
                isCompleted: false,
              ),

              const Spacer(),

              AppButton(
                text: AppStrings.signOut,
                onPressed: () => ref.read(authServiceProvider).signOut(),
                variant: AppButtonVariant.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isCompleted,
  }) {
    return Row(
      children: [
        Container(
          width: 44.r,
          height: 44.r,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isCompleted ? Icons.check_circle_rounded : icon,
            color: color,
            size: 22.r,
          ),
        ),
        12.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: AppTextStyles.labelLarge
                      .copyWith(color: isCompleted ? color : null)),
              Text(subtitle, style: AppTextStyles.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
