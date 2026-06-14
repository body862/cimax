import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/series_model.dart';
import 'movies_provider.dart';

// ── Series Providers ──────────────────────────
final trendingSeriesProvider = FutureProvider<List<SeriesModel>>((ref) {
  return ref.watch(tmdbServiceProvider).getTrendingSeries();
});

final popularSeriesProvider = FutureProvider<List<SeriesModel>>((ref) {
  return ref.watch(tmdbServiceProvider).getPopularSeries();
});

final topRatedSeriesProvider = FutureProvider<List<SeriesModel>>((ref) {
  return ref.watch(tmdbServiceProvider).getTopRatedSeries();
});

// ── Series Detail ─────────────────────────────
final seriesDetailProvider =
FutureProvider.family<SeriesModel, int>((ref, id) {
  return ref.watch(tmdbServiceProvider).getSeriesDetails(id);
});