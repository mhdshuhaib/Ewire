import 'package:flutter/material.dart';

/// Central color palette for the LuxeShop application.
class AppColors {
  AppColors._();

  // Brand / Primary
  static const Color primary = Color(0xFF3525CD);
  static const Color primaryLight = Color(0xFF4F46E5); // primary_container/overridePrimaryColor
  static const Color primaryDark = Color(0xFF0F0069);  // on_primary_fixed

  // Secondary / Accent
  static const Color secondary = Color(0xFF00687A);
  static const Color secondaryContainer = Color(0xFF57DFFE);
  static const Color accent = Color(0xFF06B6D4); // Cyan
  static const Color accentAmber = Color(0xFFF59E0B); // Amber / Ratings

  // Backgrounds
  static const Color backgroundLight = Color(0xFFF9F9FF);
  static const Color backgroundDark = Color(0xFF0B0F19); // Deep Navy
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF111827); // Dark Surface
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1F2937); // Elevated Card

  // Text
  static const Color textPrimaryLight = Color(0xFF141B2B);
  static const Color textPrimaryDark = Color(0xFFEDF0FF);
  static const Color textSecondaryLight = Color(0xFF464555);
  static const Color textSecondaryDark = Color(0xFFC7C4D8);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFBA1A1A);
  static const Color info = Color(0xFF06B6D4);

  // Misc
  static const Color divider = Color(0xFFC7C4D8);
  static const Color outline = Color(0xFF777587);
  static const Color shimmerBase = Color(0xFFE9EDFF);
  static const Color shimmerHighlight = Color(0xFFF1F3FF);
  static const Color starRating = Color(0xFFF59E0B);
  static const Color discount = Color(0xFFBA1A1A);
}
