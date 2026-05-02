import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/models/provider_model.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/service_icon_widget.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  // Form data
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _makeCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();

  File? _profilePhoto;
  final List<ServiceType> _selectedServices = [];
  final List<File> _documents = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _plateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image != null) setState(() => _profilePhoto = File(image.path));
  }

  Future<void> _pickDocument() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image != null) setState(() => _documents.add(File(image.path)));
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _submit();
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _submit() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _isLoading = true);
    try {
      // Upload profile photo
      String? photoUrl;
      if (_profilePhoto != null) {
        final ref = FirebaseStorage.instance
            .ref('providers/$uid/profile.jpg');
        await ref.putFile(_profilePhoto!);
        photoUrl = await ref.getDownloadURL();
      }

      // Upload documents
      final docUrls = <String>[];
      for (int i = 0; i < _documents.length; i++) {
        final ref = FirebaseStorage.instance
            .ref('providers/$uid/docs/doc_$i.jpg');
        await ref.putFile(_documents[i]);
        docUrls.add(await ref.getDownloadURL());
      }

      // Create provider profile
      await ref.read(authServiceProvider).createProviderProfile(
            uid: uid,
            name: _nameCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            serviceTypes: _selectedServices,
            vehicleInfo: VehicleInfo(
              make: _makeCtrl.text.trim(),
              model: _modelCtrl.text.trim(),
              year: _yearCtrl.text.trim(),
              plateNumber: _plateCtrl.text.trim(),
            ),
            photoUrl: photoUrl,
          );

      // Update docs separately
      if (docUrls.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('providers')
            .doc(uid)
            .update({'documents': docUrls});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                children: [
                  Row(
                    children: List.generate(4, (index) {
                      return Expanded(
                        child: Container(
                          height: 4.h,
                          margin: EdgeInsets.symmetric(horizontal: 2.w),
                          decoration: BoxDecoration(
                            color: index <= _currentPage
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                        ),
                      );
                    }),
                  ),
                  12.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Шаг ${_currentPage + 1} из 4',
                        style: AppTextStyles.caption,
                      ),
                      Text(
                        AppStrings.onboardingTitle,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) =>
                    setState(() => _currentPage = page),
                children: [
                  _buildPersonalInfoPage(),
                  _buildServicesPage(),
                  _buildVehiclePage(),
                  _buildDocumentsPage(),
                ],
              ),
            ),

            // Navigation buttons
            Padding(
              padding: EdgeInsets.all(24.r),
              child: Row(
                children: [
                  if (_currentPage > 0) ...[
                    Expanded(
                      child: AppButton(
                        text: AppStrings.back,
                        onPressed: _prevPage,
                        variant: AppButtonVariant.outline,
                      ),
                    ),
                    16.horizontalSpace,
                  ],
                  Expanded(
                    flex: _currentPage > 0 ? 2 : 1,
                    child: AppButton(
                      text: _currentPage == 3
                          ? 'Отправить на проверку'
                          : AppStrings.next,
                      onPressed: _nextPage,
                      isLoading: _isLoading,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoPage() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.personalInfo, style: AppTextStyles.displaySmall),
          8.verticalSpace,
          Text(
            'Расскажите о себе',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
          32.verticalSpace,

          // Profile photo
          Center(
            child: GestureDetector(
              onTap: _pickProfilePhoto,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 52.r,
                    backgroundColor: AppColors.lightBg,
                    backgroundImage: _profilePhoto != null
                        ? FileImage(_profilePhoto!)
                        : null,
                    child: _profilePhoto == null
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
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(Icons.camera_alt_rounded,
                          size: 16.r, color: AppColors.textOnPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          8.verticalSpace,
          Center(
            child: Text(AppStrings.selectPhoto,
                style: AppTextStyles.bodySmall),
          ),
          32.verticalSpace,

          AppTextField(
            label: AppStrings.fullName,
            hint: 'Иван Иванов',
            controller: _nameCtrl,
            prefixIcon: Icon(Icons.person_outline_rounded,
                size: 20.r, color: AppColors.textTertiary),
          ),
          16.verticalSpace,

          AppTextField(
            label: AppStrings.phoneNumber,
            hint: '+998 90 123 45 67',
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            prefixIcon: Icon(Icons.phone_outlined,
                size: 20.r, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesPage() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.serviceTypes, style: AppTextStyles.displaySmall),
          8.verticalSpace,
          Text(
            AppStrings.selectServices,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
          32.verticalSpace,

          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.3,
              children: ServiceType.values.map((type) {
                final isSelected = _selectedServices.contains(type);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedServices.remove(type);
                      } else {
                        _selectedServices.add(type);
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : AppColors.lightBg,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ServiceIconWidget(serviceType: type, size: 40),
                        10.verticalSpace,
                        Text(
                          type.label,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: isSelected
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (isSelected) ...[
                          6.verticalSpace,
                          Icon(Icons.check_circle_rounded,
                              size: 16.r, color: AppColors.primary),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclePage() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.vehicleInfo, style: AppTextStyles.displaySmall),
          8.verticalSpace,
          Text(
            'Данные вашего рабочего транспорта',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
          32.verticalSpace,

          AppTextField(
            label: AppStrings.vehicleMake,
            hint: 'Toyota, Chevrolet...',
            controller: _makeCtrl,
          ),
          16.verticalSpace,

          AppTextField(
            label: AppStrings.vehicleModel,
            hint: 'Camry, Nexia...',
            controller: _modelCtrl,
          ),
          16.verticalSpace,

          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: AppStrings.vehicleYear,
                  hint: '2020',
                  controller: _yearCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
              16.horizontalSpace,
              Expanded(
                child: AppTextField(
                  label: AppStrings.vehiclePlate,
                  hint: '01 A 123 BC',
                  controller: _plateCtrl,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsPage() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.documents, style: AppTextStyles.displaySmall),
          8.verticalSpace,
          Text(
            AppStrings.uploadDocuments,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
          24.verticalSpace,

          // Document list
          ..._documents.asMap().entries.map((entry) {
            final index = entry.key;
            final file = entry.value;
            return Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.file(file,
                        width: 48.r, height: 48.r, fit: BoxFit.cover),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Text(
                      'Документ ${index + 1}',
                      style: AppTextStyles.labelMedium,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded,
                        size: 20.r, color: AppColors.error),
                    onPressed: () =>
                        setState(() => _documents.removeAt(index)),
                  ),
                ],
              ),
            );
          }),

          // Add document button
          GestureDetector(
            onTap: _pickDocument,
            child: Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: AppColors.lightBg,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                    color: AppColors.border, style: BorderStyle.solid),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined,
                      size: 24.r, color: AppColors.primary),
                  12.horizontalSpace,
                  Text(AppStrings.uploadDocument,
                      style: AppTextStyles.labelLarge
                          .copyWith(color: AppColors.primary)),
                ],
              ),
            ),
          ),

          16.verticalSpace,
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 18.r, color: AppColors.info),
                12.horizontalSpace,
                Expanded(
                  child: Text(
                    'Загрузите: технический паспорт, водительские права и страховку',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.info),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
