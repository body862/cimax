import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary Palette ───────────────────────────────
  static const Color primary        = Color(0xFF1DB954);
  static const Color primaryLight   = Color(0xFF2ECC71);
  static const Color primaryDark    = Color(0xFF158A3E);

  // ── Background ────────────────────────────────────
  static const Color bgMain         = Color(0xFF070B14);
  static const Color bgCard         = Color(0xFF0D1117);
  static const Color bgSurface      = Color(0xFF141B2D);
  static const Color bgElevated     = Color(0xFF1A2340);

  // ── Text ──────────────────────────────────────────
  static const Color textPrimary    = Color(0xFFFFFFFF);
  static const Color textSecondary  = Color(0xFFAABBCC);
  static const Color textMuted      = Color(0xFF5A6A8A);
  static const Color textHint       = Color(0xFF3A4A6A);

  // ── Border ────────────────────────────────────────
  static const Color border         = Color(0xFF1E2A4A);
  static const Color borderLight    = Color(0xFF2A3A6A);

  // ── Accent ────────────────────────────────────────
  static const Color rating         = Color(0xFFF5A623);
  static const Color success        = Color(0xFF2ECC71);
  static const Color error          = Color(0xFFE74C3C);
  static const Color warning        = Color(0xFFF39C12);

  // ── Gradient ──────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryDark, primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Colors.transparent, Color(0xCC0D1117)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF0A1A0F), bgMain],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}