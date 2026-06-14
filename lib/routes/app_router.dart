import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/browse/browse_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/details/movie_detail_screen.dart';
import '../screens/details/series_detail_screen.dart';
import '../screens/watchlist/watchlist_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../widgets/bottom_nav_bar.dart';

// ── Route Names ───────────────────────────────────
class AppRoutes {
  AppRoutes._();

  static const String splash        = '/';
  static const String onboarding    = '/onboarding';
  static const String login         = '/login';
  static const String register      = '/register';
  static const String forgotPass    = '/forgot-password';
  static const String home          = '/home';
  static const String browse        = '/browse';
  static const String search        = '/search';
  static const String movieDetail   = '/movie/:id';
  static const String seriesDetail  = '/series/:id';
  static const String watchlist     = '/watchlist';
  static const String profile       = '/profile';
  static const String editProfile   = '/profile/edit';

  static String movieDetailPath(int id)  => '/movie/$id';
  static String seriesDetailPath(int id) => '/series/$id';
}

// ── Router Provider ───────────────────────────────
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isSplash   = state.matchedLocation == AppRoutes.splash;
      final isAuth     = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.forgotPass ||
          state.matchedLocation == AppRoutes.onboarding;

      if (isSplash) return null;
      if (!isLoggedIn && !isAuth) return AppRoutes.login;
      if (isLoggedIn && isAuth) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPass,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),

      // ── Main Shell (Bottom Nav) ──────────────────
      ShellRoute(
        builder: (context, state, child) => BottomNavBar(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (_, __) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.browse,
            builder: (_, __) => const BrowseScreen(),
          ),
          GoRoute(
            path: AppRoutes.search,
            builder: (_, __) => const SearchScreen(),
          ),
          GoRoute(
            path: AppRoutes.watchlist,
            builder: (_, __) => const WatchlistScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),

      // ── Detail Pages (Full Screen) ───────────────
      GoRoute(
        path: AppRoutes.movieDetail,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return MovieDetailScreen(movieId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.seriesDetail,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return SeriesDetailScreen(seriesId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, __) => const EditProfileScreen(),
      ),
    ],
  );
});