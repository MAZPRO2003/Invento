import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette
  static const Color primary = Color(0xFF0F172A); // Deep Navy
  static const Color primaryLight = Color(0xFF1E293B);
  static const Color accent = Color(0xFF10B981); // Emerald/Mint
  static const Color accentLight = Color(0xFFD1FAE5);

  // Neutral Palette
  static const Color background = Color(0xFFF8FAFC);
  static const Color cardBackground = Colors.white;
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Glassmorphism Colors
  static Color glassWhite = Colors.white .withValues(alpha: 0.7);
  static Color glassBorder = Colors.white .withValues(alpha: 0.3);
  static Color glassShadow = Colors.black .withValues(alpha: 0.05);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
