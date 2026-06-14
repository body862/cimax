import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/watchlist_service.dart';
import '../models/movie_model.dart';
import '../models/series_model.dart';
import 'movies_provider.dart';

// ── Watchlist Service ─────────────────────────
final watchlistServiceProvider =
Provider<WatchlistService>((ref) => WatchlistService());

// ── Watchlist IDs ─────────────────────────────
final watchlistProvider =
FutureProvider<Map<String, List<int>>>((ref) {
  return ref.watch(watchlistServiceProvider).getWatchlist();
});

// ── Watchlist Notifier ────────────────────────
class WatchlistNotifier extends StateNotifier<Set<String>> {
  final WatchlistService _service;
  final Ref _ref;

  WatchlistNotifier(this._service, this._ref) : super({});

  String _movieKey(int id) => 'movie_$id';
  String _seriesKey(int id) => 'series_$id';

  bool isMovieInWatchlist(int id) => state.contains(_movieKey(id));
  bool isSeriesInWatchlist(int id) => state.contains(_seriesKey(id));

  Future<void> loadWatchlist() async {
    final data = await _service.getWatchlist();
    final keys = <String>{};
    for (final id in data['movies'] ?? []) keys.add(_movieKey(id));
    for (final id in data['series'] ?? []) keys.add(_seriesKey(id));
    state = keys;
  }

  Future<bool> toggleMovie(int id) async {
    final result = await _service.toggleMovie(id);
    final newState = Set<String>.from(state);
    result ? newState.add(_movieKey(id)) : newState.remove(_movieKey(id));
    state = newState;
    return result;
  }

  Future<bool> toggleSeries(int id) async {
    final result = await _service.toggleSeries(id);
    final newState = Set<String>.from(state);
    result ? newState.add(_seriesKey(id)) : newState.remove(_seriesKey(id));
    state = newState;
    return result;
  }
}

final watchlistNotifierProvider =
StateNotifierProvider<WatchlistNotifier, Set<String>>((ref) {
  final notifier = WatchlistNotifier(
    ref.read(watchlistServiceProvider),
    ref,
  );
  notifier.loadWatchlist();
  return notifier;
});

// ── Watchlist Movies & Series ─────────────────
final watchlistMoviesProvider = FutureProvider<List<MovieModel>>((ref) async {
  final data = await ref.watch(watchlistServiceProvider).getWatchlist();
  final ids = data['movies'] ?? [];
  final tmdb = ref.read(tmdbServiceProvider);
  final movies = await Future.wait(
    ids.map((id) => tmdb.getMovieDetails(id)),
  );
  return movies;
});

final watchlistSeriesProvider = FutureProvider<List<SeriesModel>>((ref) async {
  final data = await ref.watch(watchlistServiceProvider).getWatchlist();
  final ids = data['series'] ?? [];
  final tmdb = ref.read(tmdbServiceProvider);
  final series = await Future.wait(
    ids.map((id) => tmdb.getSeriesDetails(id)),
  );
  return series;
});