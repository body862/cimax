import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'movies_provider.dart';

// ── Search Query ──────────────────────────────
final searchQueryProvider = StateProvider<String>((ref) => '');

// ── Search Results ────────────────────────────
final searchResultsProvider = FutureProvider<List<dynamic>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return Future.value([]);
  return ref.watch(tmdbServiceProvider).searchMulti(query);
});