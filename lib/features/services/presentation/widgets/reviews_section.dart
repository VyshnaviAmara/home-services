import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/review_entity.dart';

import '../../../../core/theme/semantic_colors.dart';
class ReviewsSection extends StatelessWidget {
  const ReviewsSection({
    super.key,
    required this.reviews,
    required this.averageRating,
    required this.reviewCount,
  });

  final List<ReviewEntity> reviews;
  final double averageRating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: context.semantic.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFFFB800), size: 22),
                  const SizedBox(width: 6),
                  Text(
                    Formatters.rating(averageRating),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: context.semantic.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Text(
              '$reviewCount reviews',
              style: TextStyle(color: context.semantic.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...reviews.map((r) => _ReviewCard(review: r)),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final ReviewEntity review;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.semantic.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.semantic.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: context.semantic.primaryLight,
                child: Text(
                  review.userName.isNotEmpty ? review.userName[0] : '?',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      review.createdAt,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.semantic.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFB800)),
                  const SizedBox(width: 2),
                  Text(Formatters.rating(review.rating)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.comment,
            style: TextStyle(
              fontSize: 14,
              color: context.semantic.textPrimary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
