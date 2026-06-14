import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/movies_provider.dart';
import '../../providers/series_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/helpers.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/genre_chip.dart';
import '../../models/genre_model.dart';
import 'cast_section.dart';

// ── Trailer Providers ─────────────────────────
final movieTrailerProvider = FutureProvider.family<String?, int>(
      (ref, id) => ref.watch(tmdbServiceProvider).getMovieTrailerKey(id),
);

final seriesTrailerProvider = FutureProvider.family<String?, int>(
      (ref, id) => ref.watch(tmdbServiceProvider).getSeriesTrailerKey(id),
);

// ── Launch YouTube ────────────────────────────
Future<void> _openTrailer(String? key, BuildContext context) async {
  if (key == null || key.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('الإعلان غير متاح'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }
  final url = Uri.parse('https://www.youtube.com/watch?v=$key');
  if (await canLaunchUrl(url)) {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }
}

// ── Movie Detail Screen ───────────────────────
class MovieDetailScreen extends ConsumerWidget {
  final int movieId;
  const MovieDetailScreen({super.key, required this.movieId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movieAsync = ref.watch(movieDetailProvider(movieId));
    final trailerAsync = ref.watch(movieTrailerProvider(movieId));

    return movieAsync.when(
      data: (movie) => Scaffold(
        backgroundColor: AppColors.bgMain,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor: AppColors.bgMain,
              leading: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_ios_rounded,
                      color: Colors.white, size: 18),
                ),
                onPressed: () => context.pop(),
              ),
              actions: [
                Consumer(builder: (_, ref, __) {
                  final watchlist = ref.watch(watchlistNotifierProvider);
                  final isIn = watchlist.contains('movie_$movieId');
                  return IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isIn ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                        color: isIn ? AppColors.primaryLight : Colors.white,
                        size: 20,
                      ),
                    ),
                    onPressed: () => ref
                        .read(watchlistNotifierProvider.notifier)
                        .toggleMovie(movieId),
                  );
                }),
                const SizedBox(width: 4),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: AppHelpers.backdropUrl(movie.backdropPath, size: 'lg'),
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppColors.bgSurface),
                      errorWidget: (_, __, ___) => Container(color: AppColors.bgSurface),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, AppColors.bgMain],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(movie.title,
                              style: AppTextStyles.headlineLarge),
                        ),
                        const SizedBox(width: 8),
                        _Badge(label: 'HD', color: AppColors.primary),
                        const SizedBox(width: 6),
                        if (movie.adult)
                          const _Badge(label: '+18', color: AppColors.error),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      children: [
                        _MetaItem(icon: Icons.calendar_today_outlined,
                            label: AppHelpers.formatYear(movie.releaseDate)),
                        _MetaItem(icon: Icons.language_outlined,
                            label: AppHelpers.languageLabel(movie.originalLanguage)),
                        _MetaItem(icon: Icons.visibility_outlined,
                            label: AppHelpers.formatCount(movie.voteCount)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    RatingStars(rating: movie.voteAverage),
                    const SizedBox(height: 16),

                    // ── Watch Now Button ──────────
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                  'خاصية المشاهدة المباشرة قيد التطوير'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('مشاهدة الآن'),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ── Trailer Button ────────────
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final key = trailerAsync.valueOrNull;
                          _openTrailer(key, context);
                        },
                        icon: const Icon(Icons.movie_outlined, size: 18),
                        label: trailerAsync.isLoading
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryLight),
                        )
                            : const Text('مشاهدة الإعلان على YouTube'),
                      ),
                    ),
                    const SizedBox(height: 20),

                    if (movie.overview != null && movie.overview!.isNotEmpty) ...[
                      Text('القصة', style: AppTextStyles.titleLarge),
                      const SizedBox(height: 8),
                      _ExpandableText(text: movie.overview!),
                      const SizedBox(height: 20),
                    ],

                    if (movie.genreIds.isNotEmpty) ...[
                      Text('التصنيفات', style: AppTextStyles.titleLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: movie.genreIds.map((id) {
                          final genre = GenreModel.movieGenres.firstWhere(
                                  (g) => g.id == id,
                              orElse: () => GenreModel(id: id, name: ''));
                          return genre.name.isNotEmpty
                              ? GenreChip(label: genre.name)
                              : const SizedBox.shrink();
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                    ],

                    CastSection(mediaId: movieId, isMovie: true),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      loading: () => const Scaffold(
        backgroundColor: AppColors.bgMain,
        body: Center(
            child: CircularProgressIndicator(color: AppColors.primaryLight)),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppColors.bgMain,
        body: AppErrorWidget(
          message: e.toString(),
          onRetry: () => ref.refresh(movieDetailProvider(movieId)),
        ),
      ),
    );
  }
}

// ── Series Detail Screen ──────────────────────
class SeriesDetailScreen extends ConsumerWidget {
  final int seriesId;
  const SeriesDetailScreen({super.key, required this.seriesId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seriesAsync = ref.watch(seriesDetailProvider(seriesId));
    final trailerAsync = ref.watch(seriesTrailerProvider(seriesId));

    return seriesAsync.when(
      data: (series) => Scaffold(
        backgroundColor: AppColors.bgMain,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor: AppColors.bgMain,
              leading: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_ios_rounded,
                      color: Colors.white, size: 18),
                ),
                onPressed: () => context.pop(),
              ),
              actions: [
                Consumer(builder: (_, ref, __) {
                  final watchlist = ref.watch(watchlistNotifierProvider);
                  final isIn = watchlist.contains('series_$seriesId');
                  return IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isIn ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                        color: isIn ? AppColors.primaryLight : Colors.white,
                        size: 20,
                      ),
                    ),
                    onPressed: () => ref
                        .read(watchlistNotifierProvider.notifier)
                        .toggleSeries(seriesId),
                  );
                }),
                const SizedBox(width: 4),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: AppHelpers.backdropUrl(series.backdropPath, size: 'lg'),
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppColors.bgSurface),
                      errorWidget: (_, __, ___) => Container(color: AppColors.bgSurface),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, AppColors.bgMain],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(series.name, style: AppTextStyles.headlineLarge),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      children: [
                        _MetaItem(icon: Icons.calendar_today_outlined,
                            label: AppHelpers.formatYear(series.firstAirDate)),
                        if (series.numberOfSeasons != null)
                          _MetaItem(icon: Icons.tv_outlined,
                              label: '${series.numberOfSeasons} مواسم'),
                        if (series.numberOfEpisodes != null)
                          _MetaItem(icon: Icons.video_library_outlined,
                              label: '${series.numberOfEpisodes} حلقة'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    RatingStars(rating: series.voteAverage),
                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                  'خاصية المشاهدة المباشرة قيد التطوير'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('مشاهدة الآن'),
                      ),
                    ),
                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final key = trailerAsync.valueOrNull;
                          _openTrailer(key, context);
                        },
                        icon: const Icon(Icons.movie_outlined, size: 18),
                        label: trailerAsync.isLoading
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryLight),
                        )
                            : const Text('مشاهدة الإعلان على YouTube'),
                      ),
                    ),
                    const SizedBox(height: 20),

                    if (series.overview != null && series.overview!.isNotEmpty) ...[
                      Text('القصة', style: AppTextStyles.titleLarge),
                      const SizedBox(height: 8),
                      _ExpandableText(text: series.overview!),
                      const SizedBox(height: 20),
                    ],

                    CastSection(mediaId: seriesId, isMovie: false),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      loading: () => const Scaffold(
        backgroundColor: AppColors.bgMain,
        body: Center(
            child: CircularProgressIndicator(color: AppColors.primaryLight)),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppColors.bgMain,
        body: AppErrorWidget(
          onRetry: () => ref.refresh(seriesDetailProvider(seriesId)),
        ),
      ),
    );
  }
}

// ── Shared Widgets ────────────────────────────
class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(label,
          style: AppTextStyles.badgeText.copyWith(color: color)),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.textMuted, size: 14),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.labelMedium),
      ],
    );
  }
}

class _ExpandableText extends StatefulWidget {
  final String text;
  const _ExpandableText({required this.text});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          style: AppTextStyles.bodyMedium,
          maxLines: _expanded ? null : 3,
          overflow: _expanded ? null : TextOverflow.ellipsis,
        ),
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _expanded ? 'أقل' : 'المزيد',
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.primaryLight),
            ),
          ),
        ),
      ],
    );
  }
}