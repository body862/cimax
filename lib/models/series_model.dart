class SeriesModel {
  final int id;
  final String name;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final int voteCount;
  final String? firstAirDate;
  final List<int> genreIds;
  final String? originalLanguage;
  final double popularity;
  final int? numberOfSeasons;
  final int? numberOfEpisodes;
  final String? status;
  const SeriesModel({
    required this.id,
    required this.name,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.firstAirDate,
    this.genreIds = const [],
    this.originalLanguage,
    this.popularity = 0.0,
    this.numberOfSeasons,
    this.numberOfEpisodes,
    this.status,
  });
  factory SeriesModel.fromJson(Map<String, dynamic> json) {
    return SeriesModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? json['title'] ?? '',
      overview: json['overview'],
      posterPath: json['poster_path'],
      backdropPath: json['backdrop_path'],
      voteAverage: (json['vote_average'] ?? 0).toDouble(),
      voteCount: json['vote_count'] ?? 0,
      firstAirDate: json['first_air_date'],
      genreIds: List<int>.from(json['genre_ids'] ?? []),
      originalLanguage: json['original_language'],
      popularity: (json['popularity'] ?? 0).toDouble(),
      numberOfSeasons: json['number_of_seasons'],
      numberOfEpisodes: json['number_of_episodes'],
      status: json['status'],
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'overview': overview,
    'poster_path': posterPath,
    'backdrop_path': backdropPath,
    'vote_average': voteAverage,
    'vote_count': voteCount,
    'first_air_date': firstAirDate,
    'genre_ids': genreIds,
    'original_language': originalLanguage,
    'popularity': popularity,
    'number_of_seasons': numberOfSeasons,
    'number_of_episodes': numberOfEpisodes,
    'status': status,
  };
}