import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie_model.dart';
import '../services/tmdb_service.dart';

// ── TMDB Service ──────────────────────────────
final tmdbServiceProvider = Provider<TmdbService>((ref) => TmdbService());

// ── Movies Providers ──────────────────────────
final trendingMoviesProvider = FutureProvider<List<MovieModel>>((ref) {
  return ref.watch(tmdbServiceProvider).getTrendingMovies();
});

final popularMoviesProvider = FutureProvider<List<MovieModel>>((ref) {
  return ref.watch(tmdbServiceProvider).getPopularMovies();
});

final topRatedMoviesProvider = FutureProvider<List<MovieModel>>((ref) {
  return ref.watch(tmdbServiceProvider).getTopRatedMovies();
});

final nowPlayingMoviesProvider = FutureProvider<List<MovieModel>>((ref) {
  return ref.watch(tmdbServiceProvider).getNowPlayingMovies();
});

final upcomingMoviesProvider = FutureProvider<List<MovieModel>>((ref) {
  return ref.watch(tmdbServiceProvider).getUpcomingMovies();
});

// ── Movie Detail ──────────────────────────────
final movieDetailProvider =
FutureProvider.family<MovieModel, int>((ref, id) {
  return ref.watch(tmdbServiceProvider).getMovieDetails(id);
});