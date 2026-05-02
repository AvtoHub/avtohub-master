import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authServiceProvider).registerWithEmail(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_errorMessage(e.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _errorMessage(String error) {
    if (error.contains('email-already-in-use')) {
      return 'Email уже зарегистрирован';
    }
    if (error.contains('weak-password')) return 'Слабый пароль';
    return AppStrings.unknownError;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, size: 20.r),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.signUp, style: AppTextStyles.displaySmall),
                8.verticalSpace,
                Text(
                  'Создайте аккаунт мастера AvtoHub',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
                32.verticalSpace,

                AppTextField(
                  label: AppStrings.email,
                  hint: 'master@avtohub.uz',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icon(Icons.email_outlined,
                      size: 20.r, color: AppColors.textTertiary),
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppStrings.emailRequired;
                    if (!v.contains('@')) return AppStrings.invalidEmail;
                    return null;
                  },
                ),
                16.verticalSpace,

                AppTextField(
                  label: AppStrings.password,
                  hint: 'Минимум 6 символов',
                  controller: _passwordCtrl,
                  obscureText: true,
                  prefixIcon: Icon(Icons.lock_outline_rounded,
                      size: 20.r, color: AppColors.textTertiary),
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppStrings.passwordRequired;
                    if (v.length < 6) return AppStrings.passwordTooShort;
                    return null;
                  },
                ),
                16.verticalSpace,

                AppTextField(
                  label: AppStrings.confirmPassword,
                  hint: 'Повторите пароль',
                  controller: _confirmCtrl,
                  obscureText: true,
                  prefixIcon: Icon(Icons.lock_outline_rounded,
                      size: 20.r, color: AppColors.textTertiary),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _register(),
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppStrings.passwordRequired;
                    if (v != _passwordCtrl.text) return AppStrings.passwordsNotMatch;
                    return null;
                  },
                ),
                32.verticalSpace,

                AppButton(
                  text: AppStrings.signUp,
                  onPressed: _register,
                  isLoading: _isLoading,
                ),
                24.verticalSpace,

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(AppStrings.haveAccount,
                        style: AppTextStyles.bodySmall),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        AppStrings.signIn,
                        style: AppTextStyles.labelMedium
                            .copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
