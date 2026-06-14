class AppConstants {
  AppConstants._();
  // ── App Info ───────────────────────────────────────
  static const String appName        = 'CIMAX';
  static const String appTagline     = 'Stream Beyond Limits';
  static const String appVersion     = '1.0.0';
  // ── TMDB API ───────────────────────────────────────
  static const String tmdbBaseUrl    = 'https://api.themoviedb.org/3';
  static const String tmdbImageUrl   = 'https://image.tmdb.org/t/p';
  static const String tmdbApiKey     = String.fromEnvironment('TMDB_API_KEY');
  // ── Image Sizes ────────────────────────────────────
  static const String imgPosterSm    = '$tmdbImageUrl/w185';
  static const String imgPosterMd    = '$tmdbImageUrl/w342';
  static const String imgPosterLg    = '$tmdbImageUrl/w500';
  static const String imgPosterXl    = '$tmdbImageUrl/w780';
  static const String imgBackdropSm  = '$tmdbImageUrl/w300';
  static const String imgBackdropMd  = '$tmdbImageUrl/w780';
  static const String imgBackdropLg  = '$tmdbImageUrl/w1280';
  static const String imgOriginal    = '$tmdbImageUrl/original';
  static const String imgProfile     = '$tmdbImageUrl/w185';
  // ── TMDB Endpoints ────────────────────────────────
  static const String epTrending     = '/trending/all/week';
  static const String epPopularMovies= '/movie/popular';
  static const String epTopRated     = '/movie/top_rated';
  static const String epNowPlaying   = '/movie/now_playing';
  static const String epUpcoming     = '/movie/upcoming';
  static const String epPopularSeries= '/tv/popular';
  static const String epTopRatedSeries='/tv/top_rated';
  static const String epAiringToday  = '/tv/airing_today';
  static const String epGenresMovies = '/genre/movie/list';
  static const String epGenresSeries = '/genre/tv/list';
  static const String epSearch       = '/search/multi';
  // ── Shared Preferences Keys ───────────────────────
  static const String keyOnboarded   = 'is_onboarded';
  static const String keyTheme       = 'app_theme';
  static const String keyLanguage    = 'app_language';
  static const String keyWatchlist   = 'watchlist_ids';
  // ── Firestore Collections ─────────────────────────
  static const String colUsers       = 'users';
  static const String colWatchlist   = 'watchlist';
  static const String colRatings     = 'ratings';
  // ── UI ────────────────────────────────────────────
  static const double radiusSm       = 8.0;
  static const double radiusMd       = 12.0;
  static const double radiusLg       = 16.0;
  static const double radiusXl       = 24.0;
  static const double paddingSm      = 8.0;
  static const double paddingMd      = 16.0;
  static const double paddingLg      = 24.0;
  static const double cardAspectRatio= 0.67;
  // ── Animation Durations ───────────────────────────
  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationMed  = Duration(milliseconds: 350);
  static const Duration durationSlow = Duration(milliseconds: 500);
  // ── Pagination ────────────────────────────────────
  static const int pageSize          = 20;
}