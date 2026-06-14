import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/movie_model.dart';
import '../models/series_model.dart';
import '../models/genre_model.dart';
import '../utils/constants.dart';

class TmdbService {
  late final Dio _dio;

  TmdbService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.tmdbBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }

  String get _apiKey => dotenv.env['TMDB_API_KEY'] ?? '';

  Map<String, dynamic> get _baseParams => {
    'api_key': _apiKey,
    'language': 'en-US',
  };

  List<T> _parseList<T>(
      Response res,
      T Function(Map<String, dynamic>) fromJson,
      ) {
    final results = res.data['results'] as List? ?? [];
    return results.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── Movies ────────────────────────────────────
  Future<List<MovieModel>> getTrendingMovies() async {
    final res = await _dio.get('/trending/movie/week', queryParameters: _baseParams);
    return _parseList(res, MovieModel.fromJson);
  }

  Future<List<MovieModel>> getPopularMovies({int page = 1}) async {
    final res = await _dio.get(AppConstants.epPopularMovies,
        queryParameters: {..._baseParams, 'page': page});
    return _parseList(res, MovieModel.fromJson);
  }

  Future<List<MovieModel>> getTopRatedMovies({int page = 1}) async {
    final res = await _dio.get(AppConstants.epTopRated,
        queryParameters: {..._baseParams, 'page': page});
    return _parseList(res, MovieModel.fromJson);
  }

  Future<List<MovieModel>> getNowPlayingMovies({int page = 1}) async {
    final res = await _dio.get(AppConstants.epNowPlaying,
        queryParameters: {..._baseParams, 'page': page});
    return _parseList(res, MovieModel.fromJson);
  }

  Future<List<MovieModel>> getUpcomingMovies({int page = 1}) async {
    final res = await _dio.get(AppConstants.epUpcoming,
        queryParameters: {..._baseParams, 'page': page});
    return _parseList(res, MovieModel.fromJson);
  }

  Future<MovieModel> getMovieDetails(int id) async {
    final res = await _dio.get(
      '/movie/$id',
      queryParameters: {..._baseParams, 'append_to_response': 'credits,videos,similar'},
    );
    return MovieModel.fromJson(res.data);
  }

  // ── Trailer ───────────────────────────────────
  Future<String?> getMovieTrailerKey(int id) async {
    try {
      final res = await _dio.get(
        '/movie/$id/videos',
        queryParameters: _baseParams,
      );
      final results = res.data['results'] as List? ?? [];
      // ابحث عن Trailer على YouTube
      final trailer = results.firstWhere(
            (v) => v['site'] == 'YouTube' && v['type'] == 'Trailer',
        orElse: () => results.isNotEmpty ? results.first : null,
      );
      return trailer?['key'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getSeriesTrailerKey(int id) async {
    try {
      final res = await _dio.get(
        '/tv/$id/videos',
        queryParameters: _baseParams,
      );
      final results = res.data['results'] as List? ?? [];
      final trailer = results.firstWhere(
            (v) => v['site'] == 'YouTube' && v['type'] == 'Trailer',
        orElse: () => results.isNotEmpty ? results.first : null,
      );
      return trailer?['key'] as String?;
    } catch (_) {
      return null;
    }
  }

  // ── Cast ──────────────────────────────────────
  Future<List<Map<String, dynamic>>> getMovieCast(int id) async {
    try {
      final res = await _dio.get(
        '/movie/$id/credits',
        queryParameters: _baseParams,
      );
      final cast = res.data['cast'] as List? ?? [];
      return cast.take(10).map((e) => e as Map<String, dynamic>).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getSeriesCast(int id) async {
    try {
      final res = await _dio.get(
        '/tv/$id/credits',
        queryParameters: _baseParams,
      );
      final cast = res.data['cast'] as List? ?? [];
      return cast.take(10).map((e) => e as Map<String, dynamic>).toList();
    } catch (_) {
      return [];
    }
  }

  // ── Series ────────────────────────────────────
  Future<List<SeriesModel>> getTrendingSeries() async {
    final res = await _dio.get('/trending/tv/week', queryParameters: _baseParams);
    return _parseList(res, SeriesModel.fromJson);
  }

  Future<List<SeriesModel>> getPopularSeries({int page = 1}) async {
    final res = await _dio.get(AppConstants.epPopularSeries,
        queryParameters: {..._baseParams, 'page': page});
    return _parseList(res, SeriesModel.fromJson);
  }

  Future<List<SeriesModel>> getTopRatedSeries({int page = 1}) async {
    final res = await _dio.get(AppConstants.epTopRatedSeries,
        queryParameters: {..._baseParams, 'page': page});
    return _parseList(res, SeriesModel.fromJson);
  }

  Future<SeriesModel> getSeriesDetails(int id) async {
    final res = await _dio.get(
      '/tv/$id',
      queryParameters: {..._baseParams, 'append_to_response': 'credits,videos,similar'},
    );
    return SeriesModel.fromJson(res.data);
  }

  // ── Search ────────────────────────────────────
  Future<List<dynamic>> searchMulti(String query, {int page = 1}) async {
    final res = await _dio.get(
      AppConstants.epSearch,
      queryParameters: {..._baseParams, 'query': query, 'page': page},
    );
    final results = res.data['results'] as List? ?? [];
    return results.map((e) {
      final map = e as Map<String, dynamic>;
      if (map['media_type'] == 'movie') return MovieModel.fromJson(map);
      if (map['media_type'] == 'tv') return SeriesModel.fromJson(map);
      return null;
    }).whereType<dynamic>().toList();
  }

  // ── Discover ──────────────────────────────────
  Future<List<MovieModel>> discoverMovies({
    int page = 1,
    List<int> genres = const [],
    int? yearFrom,
    int? yearTo,
    double? minRating,
    String sortBy = 'popularity.desc',
  }) async {
    final params = {
      ..._baseParams,
      'page': page,
      'sort_by': sortBy,
      if (genres.isNotEmpty) 'with_genres': genres.join(','),
      if (yearFrom != null) 'primary_release_date.gte': '$yearFrom-01-01',
      if (yearTo != null) 'primary_release_date.lte': '$yearTo-12-31',
      if (minRating != null) 'vote_average.gte': minRating,
    };
    final res = await _dio.get('/discover/movie', queryParameters: params);
    return _parseList(res, MovieModel.fromJson);
  }

  Future<List<SeriesModel>> discoverSeries({
    int page = 1,
    List<int> genres = const [],
    int? yearFrom,
    int? yearTo,
    double? minRating,
    String sortBy = 'popularity.desc',
  }) async {
    final params = {
      ..._baseParams,
      'page': page,
      'sort_by': sortBy,
      if (genres.isNotEmpty) 'with_genres': genres.join(','),
      if (yearFrom != null) 'first_air_date.gte': '$yearFrom-01-01',
      if (yearTo != null) 'first_air_date.lte': '$yearTo-12-31',
      if (minRating != null) 'vote_average.gte': minRating,
    };
    final res = await _dio.get('/discover/tv', queryParameters: params);
    return _parseList(res, SeriesModel.fromJson);
  }

  // ── Genres ────────────────────────────────────
  Future<List<GenreModel>> getMovieGenres() async {
    final res = await _dio.get(AppConstants.epGenresMovies,
        queryParameters: _baseParams);
    final genres = res.data['genres'] as List? ?? [];
    return genres.map((e) => GenreModel.fromJson(e)).toList();
  }
}