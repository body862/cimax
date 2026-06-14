import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/helpers.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final double size;
  final bool showNumber;

  const RatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.showNumber = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RatingBarIndicator(
          rating: AppHelpers.normalizeRating(rating),
          itemBuilder: (_, __) => const Icon(
            Icons.star_rounded,
            color: AppColors.rating,
          ),
          itemCount: 5,
          itemSize: size,
          unratedColor: AppColors.border,
        ),
        if (showNumber) ...[
          const SizedBox(width: 6),
          Text(
            AppHelpers.formatRating(rating),
            style: AppTextStyles.ratingText.copyWith(fontSize: size * 0.8),
          ),
        ],
      ],
    );
  }
}