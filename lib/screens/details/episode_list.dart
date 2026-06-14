import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class EpisodeList extends StatelessWidget {
  final int seriesId;
  final int seasonNumber;
  const EpisodeList(
      {super.key, required this.seriesId, required this.seasonNumber});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الحلقات', style: AppTextStyles.titleLarge),
        const SizedBox(height: 12),
        Center(
          child: Text('سيتم إضافة الحلقات قريباً',
              style: AppTextStyles.bodySmall),
        ),
      ],
    );
  }
}