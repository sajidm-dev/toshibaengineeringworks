import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF2E5BFF);
  static const Color background = Color(0xFF0F1115);
  static const Color surface = Color(0xFF1C1F26);
  static const Color card = Color(0xFF232730);
  static const Color textBody = Color(0xFF9BA1B0);
  static const Color textTitle = Colors.white;

  // New Theme Presets
  static Color getPrimary(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.midnightBlue:
        return const Color(0xFF42A5F5);
      case AppThemeMode.emeraldForest:
        return const Color(0xFF66BB6A);
      case AppThemeMode.royalPurple:
        return const Color(0xFFAB47BC);
      default:
        return primary;
    }
  }

  static Color getBackground(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.midnightBlue:
        return const Color(0xFF0D1B2A);
      case AppThemeMode.emeraldForest:
        return const Color(0xFF0B1B0B);
      case AppThemeMode.royalPurple:
        return const Color(0xFF1A0A1A);
      default:
        return background;
    }
  }

  static Color getSurface(AppThemeMode mode) {
    // Matches the logic in getTheme
    final bg = getBackground(mode);
    return paramSurface(bg);
  }

  static Color paramSurface(Color bg) => Color.lerp(bg, Colors.white, 0.05)!;

  static ThemeData getTheme(AppThemeMode mode) {
    final currentPrimary = getPrimary(mode);
    final currentBackground = getBackground(mode);
    final currentSurface = Color.lerp(currentBackground, Colors.white, 0.05)!;
    final currentCard = Color.lerp(currentBackground, Colors.white, 0.1)!;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: currentBackground,
      primaryColor: currentPrimary,
      colorScheme: ColorScheme.dark(
        primary: currentPrimary,
        surface: currentSurface,
        onSurface: textTitle,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: currentBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: textTitle,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: currentCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: currentSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: currentPrimary),
        ),
        labelStyle: const TextStyle(color: textBody),
        hintStyle: const TextStyle(color: textBody),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: textTitle,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(color: textTitle, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(color: textBody),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: currentPrimary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: currentSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData get darkTheme => getTheme(AppThemeMode.classicDark);
}

// Reuse enum from ThemeProvider if possible, or define here.
// For simplicity, I'll assume we know the enum.
enum AppThemeMode { classicDark, midnightBlue, emeraldForest, royalPurple }
