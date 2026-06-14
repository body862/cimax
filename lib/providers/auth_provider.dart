import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../firebase/auth_service.dart';
import '../models/user_model.dart';

// ── Auth Service Provider ─────────────────────
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// ── Auth State Stream ─────────────────────────
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ── Current User Data ─────────────────────────
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      return ref.read(authServiceProvider).getCurrentUserData();
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// ── Auth Notifier ─────────────────────────────
class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((user) async {
      if (user == null) {
        state = const AsyncValue.data(null);
      } else {
        final userData = await _authService.getCurrentUserData();
        state = AsyncValue.data(userData);
      }
    });
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
          () => _authService.signInWithEmail(email, password),
    );
  }

  Future<void> registerWithEmail(
      String name, String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
          () => _authService.registerWithEmail(name, email, password),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
          () => _authService.signInWithGoogle(),
    );
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = const AsyncValue.data(null);
  }
}

final authNotifierProvider =
StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});