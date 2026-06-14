import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/constants.dart';

class WatchlistService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  DocumentReference? get _userDoc => _uid == null
      ? null
      : _firestore.collection(AppConstants.colUsers).doc(_uid);

  // ── Movies ────────────────────────────────────
  Future<void> addMovieToWatchlist(int movieId) async {
    await _userDoc?.update({
      'watchlistMovies': FieldValue.arrayUnion([movieId]),
    });
  }

  Future<void> removeMovieFromWatchlist(int movieId) async {
    await _userDoc?.update({
      'watchlistMovies': FieldValue.arrayRemove([movieId]),
    });
  }

  Future<bool> isMovieInWatchlist(int movieId) async {
    final doc = await _userDoc?.get();
    if (doc == null || !doc.exists) return false;
    final data = doc.data() as Map<String, dynamic>;
    final list = List<int>.from(data['watchlistMovies'] ?? []);
    return list.contains(movieId);
  }

  // ── Series ────────────────────────────────────
  Future<void> addSeriesToWatchlist(int seriesId) async {
    await _userDoc?.update({
      'watchlistSeries': FieldValue.arrayUnion([seriesId]),
    });
  }

  Future<void> removeSeriesFromWatchlist(int seriesId) async {
    await _userDoc?.update({
      'watchlistSeries': FieldValue.arrayRemove([seriesId]),
    });
  }

  Future<bool> isSeriesInWatchlist(int seriesId) async {
    final doc = await _userDoc?.get();
    if (doc == null || !doc.exists) return false;
    final data = doc.data() as Map<String, dynamic>;
    final list = List<int>.from(data['watchlistSeries'] ?? []);
    return list.contains(seriesId);
  }

  // ── Get All ───────────────────────────────────
  Future<Map<String, List<int>>> getWatchlist() async {
    final doc = await _userDoc?.get();
    if (doc == null || !doc.exists) {
      return {'movies': [], 'series': []};
    }
    final data = doc.data() as Map<String, dynamic>;
    return {
      'movies': List<int>.from(data['watchlistMovies'] ?? []),
      'series': List<int>.from(data['watchlistSeries'] ?? []),
    };
  }

  // ── Toggle ────────────────────────────────────
  Future<bool> toggleMovie(int movieId) async {
    final isIn = await isMovieInWatchlist(movieId);
    if (isIn) {
      await removeMovieFromWatchlist(movieId);
      return false;
    } else {
      await addMovieToWatchlist(movieId);
      return true;
    }
  }

  Future<bool> toggleSeries(int seriesId) async {
    final isIn = await isSeriesInWatchlist(seriesId);
    if (isIn) {
      await removeSeriesFromWatchlist(seriesId);
      return false;
    } else {
      await addSeriesToWatchlist(seriesId);
      return true;
    }
  }
}