import 'package:flutter/material.dart';

class AppTheme {
  static const Color bg = Color(0xFF0F0F13);
  static const Color bgCard = Color(0xFF1A1A22);
  static const Color bgCardHover = Color(0xFF22222E);
  static const Color bgColumn = Color(0xFF14141C);
  static const Color border = Color(0xFF2A2A38);
  static const Color borderLight = Color(0xFF3A3A4E);

  static const Color accent = Color(0xFF6C63FF);
  static const Color accentLight = Color(0xFF8B85FF);
  static const Color accentGlow = Color(0x336C63FF);

  static const Color textPrimary = Color(0xFFF0F0F5);
  static const Color textSecondary = Color(0xFF8888AA);
  static const Color textMuted = Color(0xFF555570);

  static const Color priorityLow = Color(0xFF22C55E);
  static const Color priorityMedium = Color(0xFFEAB308);
  static const Color priorityHigh = Color(0xFFF97316);
  static const Color priorityCritical = Color(0xFFEF4444);

  static const Color statusTodo = Color(0xFF6B7280);
  static const Color statusInProgress = Color(0xFF6C63FF);
  static const Color statusReview = Color(0xFFEC4899);
  static const Color statusDone = Color(0xFF22C55E);

  static const Color overdue = Color(0xFFEF4444);

  static Color priorityColor(int index) {
    switch (index) {
      case 0:
        return priorityLow;
      case 1:
        return priorityMedium;
      case 2:
        return priorityHigh;
      case 3:
        return priorityCritical;
      default:
        return priorityMedium;
    }
  }

  static Color statusColor(int index) {
    switch (index) {
      case 0:
        return statusTodo;
      case 1:
        return statusInProgress;
      case 2:
        return statusReview;
      case 3:
        return statusDone;
      default:
        return statusTodo;
    }
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accentLight,
        surface: bgCard,
        onSurface: textPrimary,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        headlineLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
        labelLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
      ),
    );
  }
}
