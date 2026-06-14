import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class HorizontalSection extends StatelessWidget {
  final String title;
  final List<Widget> items;
  final VoidCallback? onSeeAll;
  final double height;

  const HorizontalSection({
    super.key,
    required this.title,
    required this.items,
    this.onSeeAll,
    this.height = 210,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.titleLarge),
              if (onSeeAll != null)
                GestureDetector(
                  onTap: onSeeAll,
                  child: Text(
                    'عرض الكل',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primaryLight,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // List
        SizedBox(
          height: height,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: items[i],
            ),
          ),
        ),
      ],
    );
  }
}