import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/movies_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/constants.dart';

// ── Cast Provider ─────────────────────────────
final movieCastProvider = FutureProvider.family<List<Map<String, dynamic>>, int>(
      (ref, id) => ref.watch(tmdbServiceProvider).getMovieCast(id),
);

final seriesCastProvider = FutureProvider.family<List<Map<String, dynamic>>, int>(
      (ref, id) => ref.watch(tmdbServiceProvider).getSeriesCast(id),
);

class CastSection extends ConsumerWidget {
  final int mediaId;
  final bool isMovie;
  const CastSection({super.key, required this.mediaId, required this.isMovie});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final castAsync = isMovie
        ? ref.watch(movieCastProvider(mediaId))
        : ref.watch(seriesCastProvider(mediaId));

    return castAsync.when(
      data: (cast) {
        if (cast.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('أبطال العمل', style: AppTextStyles.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: cast.length,
                itemBuilder: (_, i) => _CastItem(cast: cast[i]),
              ),
            ),
          ],
        );
      },
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('أبطال العمل', style: AppTextStyles.titleLarge),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 6,
              itemBuilder: (_, __) => const Padding(
                padding: EdgeInsets.only(right: 12),
                child: _CastPlaceholder(),
              ),
            ),
          ),
        ],
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _CastItem extends StatelessWidget {
  final Map<String, dynamic> cast;
  const _CastItem({required this.cast});

  @override
  Widget build(BuildContext context) {
    final profilePath = cast['profile_path'] as String?;
    final name = cast['name'] as String? ?? '';
    final character = cast['character'] as String? ?? '';
    final imageUrl = profilePath != null
        ? '${AppConstants.imgProfile}$profilePath'
        : '';

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: profilePath != null
                  ? CachedNetworkImage(
                imageUrl: imageUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  width: 60,
                  height: 60,
                  color: AppColors.bgSurface,
                  child: const Icon(Icons.person_outline_rounded,
                      color: AppColors.textHint, size: 28),
                ),
                errorWidget: (_, __, ___) => Container(
                  width: 60,
                  height: 60,
                  color: AppColors.bgSurface,
                  child: const Icon(Icons.person_outline_rounded,
                      color: AppColors.textHint, size: 28),
                ),
              )
                  : Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.bgSurface,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.person_outline_rounded,
                    color: AppColors.textHint, size: 28),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              character,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textHint,
                fontSize: 9,
              ),
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _CastPlaceholder extends StatelessWidget {
  const _CastPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bgSurface,
            border: Border.all(color: AppColors.border),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 56,
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }
}