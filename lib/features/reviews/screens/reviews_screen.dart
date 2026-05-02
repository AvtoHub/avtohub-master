import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../core/models/review_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

final _reviewsProvider = StreamProvider<List<ReviewModel>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('reviews')
      .where('providerId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(ReviewModel.fromFirestore).toList());
});

class ReviewsScreen extends ConsumerWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(_reviewsProvider);

    return Scaffold(
      appBar: AppBar(
        title:
            Text('Мои отзывы', style: AppTextStyles.headlineMedium),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, size: 20.r),
          onPressed: () => context.pop(),
        ),
      ),
      body: reviewsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(AppColors.primary)),
        ),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (reviews) {
          if (reviews.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.rate_review_outlined,
                      size: 56.r, color: AppColors.textTertiary),
                  16.verticalSpace,
                  Text('Отзывов пока нет',
                      style: AppTextStyles.headlineMedium),
                  8.verticalSpace,
                  Text(
                    'Отзывы появятся после завершения заказов',
                    style: AppTextStyles.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final avgRating = reviews.isEmpty
              ? 0.0
              : reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                  reviews.length;

          return Column(
            children: [
              // Rating summary header
              Container(
                margin: EdgeInsets.all(20.r),
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.warning.withValues(alpha: 0.12),
                      AppColors.warning.withValues(alpha: 0.04),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Text(
                          avgRating.toStringAsFixed(1),
                          style: AppTextStyles.headlineLarge.copyWith(
                            fontSize: 40.sp,
                            color: AppColors.warning,
                          ),
                        ),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              i < avgRating.round()
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 16.r,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                        4.verticalSpace,
                        Text('${reviews.length} отзывов',
                            style: AppTextStyles.caption),
                      ],
                    ),
                    24.horizontalSpace,
                    Expanded(
                      child: Column(
                        children: [5, 4, 3, 2, 1].map((star) {
                          final count = reviews
                              .where((r) => r.rating.round() == star)
                              .length;
                          final pct = reviews.isEmpty
                              ? 0.0
                              : count / reviews.length;
                          return Padding(
                            padding: EdgeInsets.only(bottom: 4.h),
                            child: Row(
                              children: [
                                Text('$star',
                                    style: AppTextStyles.caption),
                                4.horizontalSpace,
                                Icon(Icons.star_rounded,
                                    size: 10.r,
                                    color: AppColors.warning),
                                6.horizontalSpace,
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(4.r),
                                    child: LinearProgressIndicator(
                                      value: pct,
                                      backgroundColor: AppColors.border,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                              AppColors.warning),
                                      minHeight: 6.h,
                                    ),
                                  ),
                                ),
                                6.horizontalSpace,
                                SizedBox(
                                  width: 20.w,
                                  child: Text('$count',
                                      style: AppTextStyles.caption,
                                      textAlign: TextAlign.end),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                      horizontal: 20.w, vertical: 4.h),
                  itemCount: reviews.length,
                  separatorBuilder: (_, __) => 12.verticalSpace,
                  itemBuilder: (ctx, i) =>
                      _ReviewCard(review: reviews[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd.MM.yyyy');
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
          Row(
            children: [
              CircleAvatar(
                radius: 20.r,
                backgroundColor: AppColors.lightBg,
                backgroundImage: review.clientPhotoUrl != null
                    ? NetworkImage(review.clientPhotoUrl!)
                    : null,
                child: review.clientPhotoUrl == null
                    ? Icon(Icons.person,
                        size: 18.r, color: AppColors.textTertiary)
                    : null,
              ),
              10.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.clientName,
                        style: AppTextStyles.labelMedium),
                    Text(fmt.format(review.createdAt),
                        style: AppTextStyles.caption),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < review.rating.round()
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 14.r,
                    color: AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            12.verticalSpace,
            Text(review.comment, style: AppTextStyles.bodySmall),
          ],
        ],
      ),
    );
  }
}
