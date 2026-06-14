import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/filter_model.dart';
import '../models/movie_model.dart';
import '../models/series_model.dart';
import 'movies_provider.dart';

// ── Filter State ──────────────────────────────
class FilterNotifier extends StateNotifier<FilterModel> {
  FilterNotifier() : super(const FilterModel());

  void setMediaType(MediaType type) =>
      state = state.copyWith(mediaType: type);

  void toggleGenre(int genreId) {
    final genres = List<int>.from(state.selectedGenres);
    genres.contains(genreId) ? genres.remove(genreId) : genres.add(genreId);
    state = state.copyWith(selectedGenres: genres);
  }

  void setYearRange(int? from, int? to) =>
      state = state.copyWith(yearFrom: from, yearTo: to);

  void setMinRating(double? rating) =>
      state = state.copyWith(minRating: rating);

  void setLanguage(String? lang) =>
      state = state.copyWith(language: lang);

  void setSortBy(SortBy sortBy) =>
      state = state.copyWith(sortBy: sortBy);

  void reset() => state = const FilterModel();
}

final filterProvider =
StateNotifierProvider<FilterNotifier, FilterModel>((ref) {
  return FilterNotifier();
});

// ── Filtered Results ──────────────────────────
final filteredMoviesProvider = FutureProvider<List<MovieModel>>((ref) {
  final filter = ref.watch(filterProvider);
  final tmdb = ref.watch(tmdbServiceProvider);

  return tmdb.discoverMovies(
    genres: filter.selectedGenres,
    yearFrom: filter.yearFrom,
    yearTo: filter.yearTo,
    minRating: filter.minRating,
    sortBy: filter.sortByParam,
  );
});

final filteredSeriesProvider = FutureProvider<List<SeriesModel>>((ref) {
  final filter = ref.watch(filterProvider);
  final tmdb = ref.watch(tmdbServiceProvider);

  return tmdb.discoverSeries(
    genres: filter.selectedGenres,
    yearFrom: filter.yearFrom,
    yearTo: filter.yearTo,
    minRating: filter.minRating,
    sortBy: filter.sortByParam,
  );
});