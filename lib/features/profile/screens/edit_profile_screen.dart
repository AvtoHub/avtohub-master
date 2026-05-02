import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/models/provider_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/service_icon_widget.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _bankCardCtrl = TextEditingController();
  final _bankPhoneCtrl = TextEditingController();
  final _makeCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _stationAddressCtrl = TextEditingController();

  List<ServiceType> _selectedServices = [];
  WorkMode _workMode = WorkMode.mobile;
  double _workRadius = 15.0;
  bool _isOnVacation = false;
  File? _newPhoto;
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _descCtrl.dispose();
    _bankCardCtrl.dispose();
    _bankPhoneCtrl.dispose();
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _plateCtrl.dispose();
    _stationAddressCtrl.dispose();
    super.dispose();
  }

  void _initFromProfile(ProviderModel profile) {
    if (_initialized) return;
    _initialized = true;
    _nameCtrl.text = profile.name;
    _phoneCtrl.text = profile.phone;
    _descCtrl.text = profile.description ?? '';
    _bankCardCtrl.text = profile.bankCard ?? '';
    _bankPhoneCtrl.text = profile.bankPhone ?? '';
    _makeCtrl.text = profile.vehicleInfo?.make ?? '';
    _modelCtrl.text = profile.vehicleInfo?.model ?? '';
    _yearCtrl.text = profile.vehicleInfo?.year ?? '';
    _plateCtrl.text = profile.vehicleInfo?.plateNumber ?? '';
    _stationAddressCtrl.text = profile.stationAddress ?? '';
    _selectedServices = [...profile.serviceTypes];
    _workMode = profile.workMode;
    _workRadius = profile.workRadius;
    _isOnVacation = profile.isOnVacation;
  }

  Future<void> _pickPhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image != null) setState(() => _newPhoto = File(image.path));
  }

  Future<void> _save() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _isLoading = true);
    try {
      String? photoUrl;
      if (_newPhoto != null) {
        final ref =
            FirebaseStorage.instance.ref('providers/$uid/profile.jpg');
        await ref.putFile(_newPhoto!);
        photoUrl = await ref.getDownloadURL();
      }

      final name = _nameCtrl.text.trim();
      final phone = _phoneCtrl.text.trim();
      final serviceTypeValues =
          _selectedServices.map((e) => e.value).toList();

      final updateData = <String, dynamic>{
        'name': name,
        'phone': phone,
        'description': _descCtrl.text.trim(),
        'serviceTypes': serviceTypeValues,
        'bankCard': _bankCardCtrl.text.trim(),
        'bankPhone': _bankPhoneCtrl.text.trim(),
        'workMode': _workMode.value,
        'workRadius': _workRadius,
        'isOnVacation': _isOnVacation,
        'stationAddress': _stationAddressCtrl.text.trim(),
        if (_workMode != WorkMode.stationary)
          'vehicleInfo': {
            'make': _makeCtrl.text.trim(),
            'model': _modelCtrl.text.trim(),
            'year': _yearCtrl.text.trim(),
            'plateNumber': _plateCtrl.text.trim(),
          },
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (photoUrl != null) updateData['photoUrl'] = photoUrl;

      final profile =
          ref.read(providerProfileProvider).valueOrNull;

      final batch = FirebaseFirestore.instance.batch();

      // Update providers collection (master app)
      batch.update(
        FirebaseFirestore.instance.collection('providers').doc(uid),
        updateData,
      );

      // Sync to users collection (client app reads this)
      final usersData = <String, dynamic>{
        'displayName': name,
        'phone': phone,
        'serviceTypes': serviceTypeValues,
        'workMode': _workMode.value,
        'isOnVacation': _isOnVacation,
        'role': 'serviceProvider',
        'rating': profile?.rating ?? 0.0,
        'reviewsCount': profile?.reviewCount ?? 0,
        'isVerified': profile?.isVerified ?? false,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (photoUrl != null) usersData['photoURL'] = photoUrl;

      batch.set(
        FirebaseFirestore.instance.collection('users').doc(uid),
        usersData,
        SetOptions(merge: true),
      );

      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Профиль сохранён!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(providerProfileProvider).valueOrNull;
    if (profile != null) _initFromProfile(profile);

    return Scaffold(
      appBar: AppBar(
        title: Text('Редактировать', style: AppTextStyles.headlineMedium),
        leading: IconButton(
          icon: Icon(Icons.close_rounded, size: 22.r),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 52.r,
                      backgroundColor: AppColors.lightBg,
                      backgroundImage: _newPhoto != null
                          ? FileImage(_newPhoto!)
                          : profile?.photoUrl != null
                              ? NetworkImage(profile!.photoUrl!)
                                  as ImageProvider
                              : null,
                      child: (_newPhoto == null && profile?.photoUrl == null)
                          ? Icon(Icons.person, size: 48.r,
                              color: AppColors.textTertiary)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 32.r,
                        height: 32.r,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(Icons.camera_alt_rounded,
                            size: 16.r,
                            color: AppColors.textOnPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            24.verticalSpace,

            Text('Личные данные', style: AppTextStyles.headlineSmall),
            16.verticalSpace,
            AppTextField(
                label: AppStrings.fullName, controller: _nameCtrl),
            16.verticalSpace,
            AppTextField(
              label: AppStrings.phoneNumber,
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
            ),
            16.verticalSpace,
            AppTextField(
              label: 'О себе',
              hint: AppStrings.descriptionHint,
              controller: _descCtrl,
              maxLines: 3,
            ),
            24.verticalSpace,

            // ── Режим работы ──────────────────────────────
            Text('Режим работы', style: AppTextStyles.headlineSmall),
            12.verticalSpace,
            ...WorkMode.values.map((mode) => _WorkModeOption(
                  mode: mode,
                  isSelected: _workMode == mode,
                  onTap: () => setState(() => _workMode = mode),
                )),
            24.verticalSpace,

            // ── Рабочий радиус ────────────────────────────
            if (_workMode != WorkMode.stationary) ...[
              Text('Рабочий радиус', style: AppTextStyles.headlineSmall),
              8.verticalSpace,
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Принимать заявки в радиусе:',
                            style: AppTextStyles.bodySmall),
                        Text(
                          '${_workRadius.toInt()} км',
                          style: AppTextStyles.labelLarge.copyWith(
                              color: AppColors.primary),
                        ),
                      ],
                    ),
                    Slider(
                      value: _workRadius,
                      min: 5,
                      max: 50,
                      divisions: 9,
                      activeColor: AppColors.primary,
                      inactiveColor:
                          AppColors.primary.withValues(alpha: 0.2),
                      onChanged: (v) =>
                          setState(() => _workRadius = v),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('5 км', style: AppTextStyles.caption),
                        Text('50 км', style: AppTextStyles.caption),
                      ],
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
            ],

            // ── Режим отпуска ─────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: _isOnVacation
                    ? AppColors.warning.withValues(alpha: 0.06)
                    : AppColors.cardBg,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: _isOnVacation
                      ? AppColors.warning
                      : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38.r,
                    height: 38.r,
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(Icons.beach_access_rounded,
                        size: 18.r, color: AppColors.warning),
                  ),
                  14.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Режим отпуска',
                            style: AppTextStyles.labelLarge),
                        3.verticalSpace,
                        Text(
                          _isOnVacation
                              ? 'Заявки временно не поступают'
                              : 'Включите, если временно недоступны',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: _isOnVacation,
                    onChanged: (v) =>
                        setState(() => _isOnVacation = v),
                    activeThumbColor: AppColors.warning,
                    activeTrackColor:
                        AppColors.warning.withValues(alpha: 0.4),
                  ),
                ],
              ),
            ),
            24.verticalSpace,

            Text(AppStrings.serviceTypes,
                style: AppTextStyles.headlineSmall),
            12.verticalSpace,
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: ServiceType.values.map((type) {
                final isSelected = _selectedServices.contains(type);
                return FilterChip(
                  label: Text(
                    type.label,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() {
                      if (isSelected) {
                        _selectedServices.remove(type);
                      } else {
                        _selectedServices.add(type);
                      }
                    });
                  },
                  avatar: Icon(
                    ServiceIconWidget.iconFor(type),
                    size: 14.r,
                    color: isSelected
                        ? Colors.white
                        : ServiceIconWidget.colorFor(type),
                  ),
                  backgroundColor: AppColors.lightBg,
                  selectedColor: AppColors.primary,
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.border,
                    width: 1,
                  ),
                  padding: EdgeInsets.symmetric(
                      horizontal: 10.w, vertical: 6.h),
                );
              }).toList(),
            ),
            24.verticalSpace,

            // Адрес СТО — только для мастеров на месте
            if (_workMode != WorkMode.mobile) ...[
              Text('Адрес СТО / мастерской',
                  style: AppTextStyles.headlineSmall),
              16.verticalSpace,
              AppTextField(
                label: 'Адрес',
                hint: 'ул. Амира Темура, 15, Ташкент',
                controller: _stationAddressCtrl,
              ),
              24.verticalSpace,
            ],

            // Данные транспорта — только для выезда
            if (_workMode != WorkMode.stationary) ...[
              Text(AppStrings.vehicleInfo,
                  style: AppTextStyles.headlineSmall),
              16.verticalSpace,
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                        label: AppStrings.vehicleMake,
                        controller: _makeCtrl),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: AppTextField(
                        label: AppStrings.vehicleModel,
                        controller: _modelCtrl),
                  ),
                ],
              ),
              16.verticalSpace,
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: AppStrings.vehicleYear,
                      controller: _yearCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: AppTextField(
                        label: AppStrings.vehiclePlate,
                        controller: _plateCtrl),
                  ),
                ],
              ),
              24.verticalSpace,
            ],

            Text(AppStrings.paymentInfo,
                style: AppTextStyles.headlineSmall),
            16.verticalSpace,
            AppTextField(
              label: AppStrings.bankCard,
              hint: '8600 xxxx xxxx xxxx',
              controller: _bankCardCtrl,
              keyboardType: TextInputType.number,
            ),
            16.verticalSpace,
            AppTextField(
              label: AppStrings.bankPhone,
              hint: '+998 90 xxx xx xx',
              controller: _bankPhoneCtrl,
              keyboardType: TextInputType.phone,
            ),
            32.verticalSpace,

            AppButton(
              text: AppStrings.save,
              onPressed: _save,
              isLoading: _isLoading,
            ),
            16.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class _WorkModeOption extends StatelessWidget {
  final WorkMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const _WorkModeOption({
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  IconData get _icon {
    switch (mode) {
      case WorkMode.mobile:
        return Icons.directions_car_rounded;
      case WorkMode.stationary:
        return Icons.store_rounded;
      case WorkMode.both:
        return Icons.sync_alt_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.06)
              : AppColors.cardBg,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : AppColors.lightBg,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                _icon,
                size: 18.r,
                color: isSelected ? AppColors.primary : AppColors.textTertiary,
              ),
            ),
            14.horizontalSpace,
            Expanded(
              child: Text(
                mode.label,
                style: AppTextStyles.labelLarge.copyWith(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              width: 20.r,
              height: 20.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(Icons.check_rounded,
                      size: 12.r, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
