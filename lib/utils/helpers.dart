import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';

class AppHelpers {
  AppHelpers._();

  static String posterUrl(String? path, {String size = 'md'}) {
    if (path == null || path.isEmpty) return '';
    switch (size) {
      case 'sm': return '${AppConstants.imgPosterSm}$path';
      case 'lg': return '${AppConstants.imgPosterLg}$path';
      case 'xl': return '${AppConstants.imgPosterXl}$path';
      default:   return '${AppConstants.imgPosterMd}$path';
    }
  }

  static String backdropUrl(String? path, {String size = 'md'}) {
    if (path == null || path.isEmpty) return '';
    switch (size) {
      case 'sm': return '${AppConstants.imgBackdropSm}$path';
      case 'lg': return '${AppConstants.imgBackdropLg}$path';
      default:   return '${AppConstants.imgBackdropMd}$path';
    }
  }

  static String profileUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return '${AppConstants.imgProfile}$path';
  }

  static String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Unknown';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy').format(date);
    } catch (_) { return dateStr; }
  }

  static String formatYear(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      return DateTime.parse(dateStr).year.toString();
    } catch (_) {
      return dateStr.length >= 4 ? dateStr.substring(0, 4) : dateStr;
    }
  }

  static String formatRating(double? rating) {
    if (rating == null) return '0.0';
    return rating.toStringAsFixed(1);
  }

  static double normalizeRating(double? rating) {
    if (rating == null) return 0;
    return (rating / 10) * 5;
  }

  static String formatRuntime(int? minutes) {
    if (minutes == null || minutes == 0) return '';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  static String formatCount(int? count) {
    if (count == null) return '0';
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }

  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade800 : Colors.green.shade800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static String mediaTypeLabel(String? type) {
    switch (type) {
      case 'movie': return 'Movie';
      case 'tv':    return 'Series';
      default:      return '';
    }
  }

  static String languageLabel(String? code) {
    const map = {
      'ar': 'Arabic', 'en': 'English', 'fr': 'French',
      'es': 'Spanish', 'ko': 'Korean', 'ja': 'Japanese',
      'tr': 'Turkish', 'hi': 'Hindi', 'de': 'German',
      'it': 'Italian', 'pt': 'Portuguese', 'ru': 'Russian',
      'zh': 'Chinese',
    };
    return map[code] ?? code ?? '';
  }
}