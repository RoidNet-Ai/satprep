import 'package:flutter/material.dart';

/// satprep identity (2026-12-17): a student's notebook on a campus quest.
/// Vivid violet + sunny yellow on white notebook paper, ink outlines and
/// sticker cards. Deliberately unlike the sibling exam apps.
class AppColors {
  AppColors._();

  static const Color violet = Color(0xFF6D28D9);
  static const Color violetDeep = Color(0xFF4C1D95);
  static const Color violetSoft = Color(0xFFEDE9FE);
  static const Color sunny = Color(0xFFFFC531);
  static const Color sunnySoft = Color(0xFFFFF3D6);
  static const Color paper = Color(0xFFFFFBF2);
  static const Color ink = Color(0xFF241B3A);
  static const Color inkSoft = Color(0xFF5B5470);
  static const Color coral = Color(0xFFFF6B5E);
  static const Color mint = Color(0xFF2FBF9B);
  static const Color sky = Color(0xFF38BDF8);

  // Legacy names kept so untouched screens compile on the new palette.
  static const Color primary = violet;
  static const Color primaryDark = Color(0xFFA78BFA);
  static const Color secondary = sunny;
  static const Color contributions = sky;
  static const Color background = paper;
  static const Color backgroundDark = Color(0xFF1B1230);
  static const Color surfaceDark = Color(0xFF2A1D4A);
  static const Color textPrimary = ink;
  static const Color textSecondary = inkSoft;
  static const Color textPrimaryDark = Color(0xFFF5F0FF);
  static const Color textSecondaryDark = Color(0xFFC4B5FD);
  static const Color positive = mint;
  static const Color negative = coral;
}
