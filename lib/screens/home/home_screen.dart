import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/movies_provider.dart';
import '../../providers/series_provider.dart';
import '../../routes/app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/movie_card.dart';
import '../../widgets/horizontal_list.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/error_widget.dart';
import 'featured_banner.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final trending = ref.watch(trendingMoviesProvider);
    final topRated = ref.watch(topRatedMoviesProvider);
    final popular = ref.watch(popularMoviesProvider);
    final trendingSeries = ref.watch(trendingSeriesProvider);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.bgMain,
            floating: true, snap: true, elevation: 0,
            title: RichText(
              text: TextSpan(children: [
                TextSpan(text: 'CI', style: AppTextStyles.appBarTitle),
                TextSpan(text: 'MAX', style: AppTextStyles.appBarTitle.copyWith(color: AppColors.primaryLight)),
              ]),
            ),
            actions: [
              IconButton(icon: const Icon(Icons.search_rounded, color: AppColors.textPrimary),
                  onPressed: () => context.go(AppRoutes.search)),
              IconButton(icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
                  onPressed: () {}),
              const SizedBox(width: 4),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                user.when(
                  data: (u) => u != null
                      ? Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Text('Hello, ${u.name?.split(' ').first ?? ''} 👋',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)))
                      : const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 8),
                _CategoryTabs(),
                const SizedBox(height: 12),
                trending.when(
                  data: (movies) => movies.isNotEmpty
                      ? FeaturedBanner(movies: movies.take(5).toList())
                      : const FeaturedShimmer(),
                  loading: () => const FeaturedShimmer(),
                  error: (_, __) => const FeaturedShimmer(),
                ),
                const SizedBox(height: 24),
                trending.when(
                  data: (movies) => HorizontalSection(title: 'Trending Now 🔥',
                      onSeeAll: () => context.go(AppRoutes.browse), height: 215,
                      items: movies.map((m) => MovieCard(movie: m)).toList()),
                  loading: () => const HorizontalListShimmer(),
                  error: (e, _) => AppErrorWidget(onRetry: () => ref.refresh(trendingMoviesProvider)),
                ),
                const SizedBox(height: 24),
                trendingSeries.when(
                  data: (series) => HorizontalSection(title: 'Popular Series 📺',
                      onSeeAll: () => context.go(AppRoutes.browse), height: 215,
                      items: series.map((s) => SeriesCard(series: s)).toList()),
                  loading: () => const HorizontalListShimmer(),
                  error: (e, _) => AppErrorWidget(onRetry: () => ref.refresh(trendingSeriesProvider)),
                ),
                const SizedBox(height: 24),
                topRated.when(
                  data: (movies) => HorizontalSection(title: 'Top Rated ⭐',
                      onSeeAll: () => context.go(AppRoutes.browse), height: 215,
                      items: movies.map((m) => MovieCard(movie: m)).toList()),
                  loading: () => const HorizontalListShimmer(),
                  error: (e, _) => AppErrorWidget(onRetry: () => ref.refresh(topRatedMoviesProvider)),
                ),
                const SizedBox(height: 24),
                popular.when(
                  data: (movies) => HorizontalSection(title: 'Popular Movies 🎬',
                      onSeeAll: () => context.go(AppRoutes.browse), height: 215,
                      items: movies.map((m) => MovieCard(movie: m)).toList()),
                  loading: () => const HorizontalListShimmer(),
                  error: (e, _) => AppErrorWidget(onRetry: () => ref.refresh(popularMoviesProvider)),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTabs extends StatefulWidget {
  @override
  State<_CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends State<_CategoryTabs> {
  int _selected = 0;
  final _tabs = ['All', 'Movies', 'Series', 'Anime', 'Documentary'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tabs.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() => _selected = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: _selected == i ? AppColors.primary : AppColors.bgSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _selected == i ? AppColors.primary : AppColors.border),
              ),
              child: Text(_tabs[i], style: AppTextStyles.labelMedium.copyWith(
                  color: _selected == i ? Colors.white : AppColors.textMuted,
                  fontWeight: _selected == i ? FontWeight.w600 : FontWeight.w400)),
            ),
          ),
        ),
      ),
    );
  }
}