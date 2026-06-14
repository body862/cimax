import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/watchlist_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/movie_card.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/error_widget.dart';

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moviesAsync = ref.watch(watchlistMoviesProvider);
    final seriesAsync = ref.watch(watchlistSeriesProvider);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: CimaxAppBar(title: 'My Watchlist'),
      body: Column(children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border)),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            labelStyle: AppTextStyles.labelLarge,
            unselectedLabelStyle: AppTextStyles.labelMedium,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textMuted,
            tabs: const [Tab(text: 'Movies'), Tab(text: 'Series')],
          ),
        ),
        Expanded(
          child: TabBarView(controller: _tabController, children: [
            moviesAsync.when(
              data: (movies) => movies.isEmpty ? _buildEmpty('movies')
                  : _buildGrid(movies.map((m) => MovieCard(movie: m)).toList()),
              loading: () => const HorizontalListShimmer(),
              error: (e, _) => AppErrorWidget(onRetry: () => ref.refresh(watchlistMoviesProvider)),
            ),
            seriesAsync.when(
              data: (series) => series.isEmpty ? _buildEmpty('series')
                  : _buildGrid(series.map((s) => SeriesCard(series: s)).toList()),
              loading: () => const HorizontalListShimmer(),
              error: (e, _) => AppErrorWidget(onRetry: () => ref.refresh(watchlistSeriesProvider)),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildEmpty(String type) {
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.bookmark_outline_rounded, color: AppColors.textHint, size: 64),
      const SizedBox(height: 16),
      Text('Your $type list is empty', style: AppTextStyles.titleMedium),
      const SizedBox(height: 8),
      Text('Add $type from the details page', style: AppTextStyles.bodySmall),
    ]));
  }

  Widget _buildGrid(List<Widget> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.55),
      itemCount: items.length,
      itemBuilder: (_, i) => items[i],
    );
  }
}