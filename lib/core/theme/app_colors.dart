import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary brand - professional teal-blue
  static const Color primary = Color(0xFF0D6E6E);
  static const Color primaryLight = Color(0xFF1A9A9A);
  static const Color primaryDark = Color(0xFF064949);

  // Accent - warm amber for Indian business feel
  static const Color accent = Color(0xFFF5A623);
  static const Color accentLight = Color(0xFFFFD166);

  // Semantic
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  // Neutrals
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE8ECF0);
  static const Color textPrimary = Color(0xFF1A2332);
  static const Color textSecondary = Color(0xFF6B7A90);
  static const Color textHint = Color(0xFF9EABB8);

  // Status
  static const Color submitted = Color(0xFF2ECC71);
  static const Color pending = Color(0xFFF39C12);
  static const Color absent = Color(0xFFE74C3C);

  // Chart colors
  static const List<Color> chartColors = [
    Color(0xFF0D6E6E),
    Color(0xFFF5A623),
    Color(0xFF3498DB),
    Color(0xFF9B59B6),
    Color(0xFF2ECC71),
    Color(0xFFE74C3C),
  ];
}
