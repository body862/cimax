import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../models/filter_model.dart';
import '../../models/movie_model.dart';
import '../../models/series_model.dart';
import '../../providers/filter_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/movie_card.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/error_widget.dart';
import 'filter_sheet.dart';

class BrowseScreen extends ConsumerWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(filterProvider);
    final moviesAsync = ref.watch(filteredMoviesProvider);
    final seriesAsync = ref.watch(filteredSeriesProvider);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: CimaxAppBar(
        title: 'Browse',
        actions: [
          Stack(children: [
            IconButton(icon: const Icon(Icons.tune_rounded, color: AppColors.textPrimary),
                onPressed: () => _showFilterSheet(context, ref)),
            if (filter.hasActiveFilters)
              Positioned(top: 8, right: 8,
                  child: Container(width: 8, height: 8,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primaryLight))),
          ]),
        ],
      ),
      body: Column(
        children: [
          _MediaTypeTabs(selected: filter.mediaType,
              onChanged: (type) => ref.read(filterProvider.notifier).setMediaType(type)),
          if (filter.hasActiveFilters) _ActiveFilters(ref: ref),
          Expanded(child: _buildResults(context, ref, filter, moviesAsync, seriesAsync)),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context, WidgetRef ref, FilterModel filter,
      AsyncValue<List<MovieModel>> moviesAsync, AsyncValue<List<SeriesModel>> seriesAsync) {
    if (filter.mediaType == MediaType.series) {
      return seriesAsync.when(
        data: (series) => _ResultsGrid(items: series.map((s) => SeriesCard(series: s, width: double.infinity)).toList(), count: series.length),
        loading: () => _GridShimmer(),
        error: (e, _) => AppErrorWidget(onRetry: () => ref.refresh(filteredSeriesProvider)),
      );
    }
    return moviesAsync.when(
      data: (movies) => _ResultsGrid(items: movies.map((m) => MovieCard(movie: m, width: double.infinity)).toList(), count: movies.length),
      loading: () => _GridShimmer(),
      error: (e, _) => AppErrorWidget(onRetry: () => ref.refresh(filteredMoviesProvider)),
    );
  }

  void _showFilterSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(context: context, backgroundColor: AppColors.bgCard,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => const FilterSheet());
  }
}

class _MediaTypeTabs extends StatelessWidget {
  final MediaType selected;
  final ValueChanged<MediaType> onChanged;
  const _MediaTypeTabs({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        _Tab(label: 'All', isSelected: selected == MediaType.all, onTap: () => onChanged(MediaType.all)),
        const SizedBox(width: 8),
        _Tab(label: 'Movies', isSelected: selected == MediaType.movie, onTap: () => onChanged(MediaType.movie)),
        const SizedBox(width: 8),
        _Tab(label: 'Series', isSelected: selected == MediaType.series, onTap: () => onChanged(MediaType.series)),
      ]),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _Tab({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Text(label, style: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? Colors.white : AppColors.textMuted,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
      ),
    );
  }
}

class _ActiveFilters extends StatelessWidget {
  final WidgetRef ref;
  const _ActiveFilters({required this.ref});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(children: [
        const Icon(Icons.filter_list_rounded, color: AppColors.primaryLight, size: 16),
        const SizedBox(width: 6),
        Text('Active filters', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primaryLight)),
        const Spacer(),
        GestureDetector(
            onTap: () => ref.read(filterProvider.notifier).reset(),
            child: Text('Clear all', style: AppTextStyles.labelMedium.copyWith(color: AppColors.error))),
      ]),
    );
  }
}

class _ResultsGrid extends StatelessWidget {
  final List<Widget> items;
  final int count;
  const _ResultsGrid({required this.items, required this.count});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.search_off_rounded, color: AppColors.textHint, size: 48),
        const SizedBox(height: 12),
        Text('No results found', style: AppTextStyles.titleMedium),
        const SizedBox(height: 4),
        Text('Try changing the filters', style: AppTextStyles.bodySmall),
      ]));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text('$count results', style: AppTextStyles.labelMedium)),
      Expanded(child: MasonryGridView.count(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10,
        itemCount: items.length,
        itemBuilder: (_, i) => items[i],
      )),
    ]);
  }
}

class _GridShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MasonryGridView.count(
        padding: const EdgeInsets.all(12),
        crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10,
        itemCount: 12, itemBuilder: (_, __) => const MovieCardShimmer());
  }
}