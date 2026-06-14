import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/movie_model.dart';
import '../../models/series_model.dart';
import '../../providers/search_provider.dart';
import '../../routes/app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/error_widget.dart';
import '../../utils/helpers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final results = ref.watch(searchResultsProvider);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        backgroundColor: AppColors.bgMain,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () {
            ref.read(searchQueryProvider.notifier).state = '';
            context.go(AppRoutes.home);
          },
        ),
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _ctrl,
            focusNode: _focus,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search movies or series...',
              hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
              filled: true,
              fillColor: AppColors.bgSurface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 18),
                  onPressed: () {
                    _ctrl.clear();
                    ref.read(searchQueryProvider.notifier).state = '';
                  })
                  : null,
            ),
            onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
          ),
        ),
      ),
      body: query.isEmpty
          ? _buildEmpty()
          : results.when(
        data: (items) => items.isEmpty ? _buildNoResults(query) : _buildResults(context, items),
        loading: () => _buildLoading(),
        error: (e, _) => AppErrorWidget(onRetry: () => ref.refresh(searchResultsProvider)),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.search_rounded, color: AppColors.textHint, size: 64),
        const SizedBox(height: 16),
        Text('Search for any movie or series', style: AppTextStyles.titleMedium),
        const SizedBox(height: 8),
        Text('Type a title in the search box above', style: AppTextStyles.bodySmall),
      ]),
    );
  }

  Widget _buildNoResults(String query) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.search_off_rounded, color: AppColors.textHint, size: 64),
        const SizedBox(height: 16),
        Text('No results for "$query"', style: AppTextStyles.titleMedium),
        const SizedBox(height: 8),
        Text('Try a different search term', style: AppTextStyles.bodySmall),
      ]),
    );
  }

  Widget _buildLoading() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Row(children: [
        LoadingShimmer(width: 60, height: 90, radius: 10),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LoadingShimmer(height: 14, radius: 6),
          const SizedBox(height: 8),
          LoadingShimmer(width: 120, height: 11, radius: 6),
          const SizedBox(height: 8),
          LoadingShimmer(width: 80, height: 11, radius: 6),
        ])),
      ]),
    );
  }

  Widget _buildResults(BuildContext context, List<dynamic> items) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(color: AppColors.border, height: 1),
      itemBuilder: (_, i) {
        final item = items[i];
        if (item is MovieModel) {
          return _SearchItem(
              title: item.title, posterPath: item.posterPath,
              year: AppHelpers.formatYear(item.releaseDate),
              rating: item.voteAverage, type: 'Movie',
              onTap: () => context.push(AppRoutes.movieDetailPath(item.id)));
        }
        if (item is SeriesModel) {
          return _SearchItem(
              title: item.name, posterPath: item.posterPath,
              year: AppHelpers.formatYear(item.firstAirDate),
              rating: item.voteAverage, type: 'Series',
              onTap: () => context.push(AppRoutes.seriesDetailPath(item.id)));
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _SearchItem extends StatelessWidget {
  final String title;
  final String? posterPath;
  final String? year;
  final double rating;
  final String type;
  final VoidCallback onTap;

  const _SearchItem({
    required this.title, required this.posterPath, required this.year,
    required this.rating, required this.type, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: AppHelpers.posterUrl(posterPath, size: 'sm'),
              width: 60, height: 88, fit: BoxFit.cover,
              placeholder: (_, __) => Container(width: 60, height: 88, color: AppColors.bgSurface),
              errorWidget: (_, __, ___) => Container(width: 60, height: 88, color: AppColors.bgSurface,
                  child: const Icon(Icons.movie_outlined, color: AppColors.textHint, size: 24)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppTextStyles.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.4))),
                child: Text(type, style: AppTextStyles.badgeText.copyWith(color: AppColors.primaryLight)),
              ),
              const SizedBox(width: 8),
              if (year != null && year!.isNotEmpty) Text(year!, style: AppTextStyles.labelMedium),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.star_rounded, color: AppColors.rating, size: 14),
              const SizedBox(width: 4),
              Text(AppHelpers.formatRating(rating), style: AppTextStyles.ratingText.copyWith(fontSize: 12)),
            ]),
          ])),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
        ]),
      ),
    );
  }
}