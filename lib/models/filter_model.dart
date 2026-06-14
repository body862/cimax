enum MediaType { all, movie, series }
enum SortBy { popularity, rating, newest, oldest }
class FilterModel {
  final MediaType mediaType;
  final List<int> selectedGenres;
  final int? yearFrom;
  final int? yearTo;
  final double? minRating;
  final String? language;
  final SortBy sortBy;
  const FilterModel({
    this.mediaType = MediaType.all,
    this.selectedGenres = const [],
    this.yearFrom,
    this.yearTo,
    this.minRating,
    this.language,
    this.sortBy = SortBy.popularity,
  });
  bool get hasActiveFilters =>
      mediaType != MediaType.all ||
          selectedGenres.isNotEmpty ||
          yearFrom != null ||
          yearTo != null ||
          minRating != null ||
          language != null;
  FilterModel copyWith({
    MediaType? mediaType,
    List<int>? selectedGenres,
    int? yearFrom,
    int? yearTo,
    double? minRating,
    String? language,
    SortBy? sortBy,
  }) {
    return FilterModel(
      mediaType: mediaType ?? this.mediaType,
      selectedGenres: selectedGenres ?? this.selectedGenres,
      yearFrom: yearFrom ?? this.yearFrom,
      yearTo: yearTo ?? this.yearTo,
      minRating: minRating ?? this.minRating,
      language: language ?? this.language,
      sortBy: sortBy ?? this.sortBy,
    );
  }
  FilterModel reset() => const FilterModel();
  String get sortByParam {
    switch (sortBy) {
      case SortBy.popularity: return 'popularity.desc';
      case SortBy.rating:     return 'vote_average.desc';
      case SortBy.newest:     return 'release_date.desc';
      case SortBy.oldest:     return 'release_date.asc';
    }
  }
}