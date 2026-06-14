import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../models/movie_model.dart';
import '../models/series_model.dart';
import '../routes/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/helpers.dart';

// ── Movie Card ────────────────────────────────
class MovieCard extends StatelessWidget {
  final MovieModel movie;
  final double width;

  const MovieCard({super.key, required this.movie, this.width = 120});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.movieDetailPath(movie.id)),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Poster
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: AppHelpers.posterUrl(movie.posterPath),
                    width: width,
                    height: width * 1.45,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      width: width,
                      height: width * 1.45,
                      color: AppColors.bgSurface,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryLight,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      width: width,
                      height: width * 1.45,
                      color: AppColors.bgSurface,
                      child: const Icon(Icons.movie_outlined,
                          color: AppColors.textHint),
                    ),
                  ),
                  // Rating Badge
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.rating.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Colors.white, size: 9),
                          const SizedBox(width: 2),
                          Text(
                            AppHelpers.formatRating(movie.voteAverage),
                            style: AppTextStyles.badgeText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              movie.title,
              style: AppTextStyles.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              AppHelpers.formatYear(movie.releaseDate),
              style: AppTextStyles.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Series Card ───────────────────────────────
class SeriesCard extends StatelessWidget {
  final SeriesModel series;
  final double width;

  const SeriesCard({super.key, required this.series, this.width = 120});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.seriesDetailPath(series.id)),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: AppHelpers.posterUrl(series.posterPath),
                    width: width,
                    height: width * 1.45,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      width: width,
                      height: width * 1.45,
                      color: AppColors.bgSurface,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryLight,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      width: width,
                      height: width * 1.45,
                      color: AppColors.bgSurface,
                      child: const Icon(Icons.tv_outlined,
                          color: AppColors.textHint),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.rating.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Colors.white, size: 9),
                          const SizedBox(width: 2),
                          Text(
                            AppHelpers.formatRating(series.voteAverage),
                            style: AppTextStyles.badgeText,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text('TV', style: AppTextStyles.badgeText),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              series.name,
              style: AppTextStyles.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              AppHelpers.formatYear(series.firstAirDate),
              style: AppTextStyles.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}