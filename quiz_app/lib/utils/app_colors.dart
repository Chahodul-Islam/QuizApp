import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF4F46E5);      // Deep Indigo
  static const Color secondary = Color(0xFF06B6D4);     // Cyan accent
  static const Color success = Color(0xFF22C55E);       // Green
  static const Color error = Color(0xFFEF4444);         // Red
  static const Color warning = Color(0xFFF59E0B);        // Amber
  static const Color background = Color(0xFFF5F7FB);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1E1B2E);
  static const Color textGrey = Color(0xFF6B7280);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}