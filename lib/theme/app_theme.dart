import 'package:flutter/material.dart';

/// App-wide theme configuration with premium dark/light modes.
class AppTheme {
  // ─── Color Palette ───────────────────────────────────────────────
  static const Color primaryDark = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF7C4DFF);
  static const Color accentColor = Color(0xFF00E5FF);
  static const Color surfaceDark = Color(0xFF1E1E2C);
  static const Color cardDark = Color(0xFF2A2A3D);
  static const Color surfaceLight = Color(0xFFF5F5FA);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color deleteRed = Color(0xFFFF5252);
  static const Color successGreen = Color(0xFF69F0AE);
  static const Color warningOrange = Color(0xFFFFAB40);

  // ─── Category Colors ─────────────────────────────────────────────
  static const Map<String, Color> categoryColors = {
    'General': Color(0xFF6C63FF),
    'Work': Color(0xFFFF6B6B),
    'Personal': Color(0xFF4ECDC4),
    'Ideas': Color(0xFFFFE66D),
    'Study': Color(0xFFA29BFE),
  };

  static Color getCategoryColor(String category) =>
      categoryColors[category] ?? primaryDark;

  // ─── Gradient Presets ────────────────────────────────────────────
  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF9B59B6), Color(0xFFE91E8C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient fabGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)],
  );

  // ─── Text Theme Helper ───────────────────────────────────────────
  static TextTheme _buildTextTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(fontFamily: 'Segoe UI', fontWeight: FontWeight.w700),
      displayMedium: base.displayMedium?.copyWith(fontFamily: 'Segoe UI', fontWeight: FontWeight.w700),
      displaySmall: base.displaySmall?.copyWith(fontFamily: 'Segoe UI', fontWeight: FontWeight.w700),
      headlineLarge: base.headlineLarge?.copyWith(fontFamily: 'Segoe UI', fontWeight: FontWeight.w600),
      headlineMedium: base.headlineMedium?.copyWith(fontFamily: 'Segoe UI', fontWeight: FontWeight.w600),
      headlineSmall: base.headlineSmall?.copyWith(fontFamily: 'Segoe UI', fontWeight: FontWeight.w600),
      titleLarge: base.titleLarge?.copyWith(fontFamily: 'Segoe UI', fontWeight: FontWeight.w600),
      titleMedium: base.titleMedium?.copyWith(fontFamily: 'Segoe UI'),
      titleSmall: base.titleSmall?.copyWith(fontFamily: 'Segoe UI'),
      bodyLarge: base.bodyLarge?.copyWith(fontFamily: 'Segoe UI'),
      bodyMedium: base.bodyMedium?.copyWith(fontFamily: 'Segoe UI'),
      bodySmall: base.bodySmall?.copyWith(fontFamily: 'Segoe UI'),
      labelLarge: base.labelLarge?.copyWith(fontFamily: 'Segoe UI', fontWeight: FontWeight.w600),
      labelMedium: base.labelMedium?.copyWith(fontFamily: 'Segoe UI'),
      labelSmall: base.labelSmall?.copyWith(fontFamily: 'Segoe UI'),
    );
  }

  // ─── Dark Theme ──────────────────────────────────────────────────
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121220),
    primaryColor: primaryDark,
    colorScheme: const ColorScheme.dark(
      primary: primaryDark,
      secondary: accentColor,
      surface: surfaceDark,
    ),
    textTheme: _buildTextTheme(ThemeData.dark().textTheme),
    cardTheme: CardThemeData(
      color: cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primaryDark,
      foregroundColor: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryDark, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
  );

  // ─── Light Theme ─────────────────────────────────────────────────
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: surfaceLight,
    primaryColor: primaryLight,
    colorScheme: const ColorScheme.light(
      primary: primaryLight,
      secondary: accentColor,
      surface: Colors.white,
    ),
    textTheme: _buildTextTheme(ThemeData.light().textTheme),
    cardTheme: CardThemeData(
      color: cardLight,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primaryLight,
      foregroundColor: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Segoe UI',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFFEEEEEE),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryLight, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
  );
}
