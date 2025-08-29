// lib/core/theme/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color surface;
  final Color onSurface;
  final Color success;
  final Color danger;
  final Color focusRing;

  const AppTheme({
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.surface,
    required this.onSurface,
    required this.success,
    required this.danger,
    required this.focusRing,
  });
}

class Themes {
  static const AppTheme mysticParchment = AppTheme(
    primary: Color(0xFF6D5E46),   // Bronze
    onPrimary: Colors.white,
    accent: Color(0xFFC8AD6A),    // Gold
    surface: Color(0xFFF5EEE3),   // Pergament
    onSurface: Color(0xFF1C1A16), // Tinte
    success: Color(0xFF3BAF7A),
    danger: Color(0xFFD14D43),
    focusRing: Color(0xFFE8DDBF),
  );

  static const AppTheme ruinNoir = AppTheme(
    primary: Color(0xFF2E3A3F),   // Dunkelgrau
    onPrimary: Colors.white,
    accent: Color(0xFF4CC38A),    // Giftgrün
    surface: Color(0xFF0F1115),   // Tiefschwarz
    onSurface: Color(0xFFE6E9EE), // Hellgrau
    success: Color(0xFF4CC38A),
    danger: Color(0xFFE45757),
    focusRing: Color(0xFF94F9C1),
  );

  static const AppTheme forestGuild = AppTheme(
    primary: Color(0xFF285C4D),   // Waldgrün
    onPrimary: Colors.white,
    accent: Color(0xFF9BC196),    // Moosgrün
    surface: Color(0xFFFAFAF7),   // Offwhite
    onSurface: Color(0xFF1D2523), // Dunkelgrün
    success: Color(0xFF3BAF7A),
    danger: Color(0xFFD14D43),
    focusRing: Color(0xFF9BC196),
  );

  static const AppTheme oceanTwilight = AppTheme(
    primary: Color(0xFF1B2D4F),   // Tiefblau
    onPrimary: Colors.white,
    accent: Color(0xFF4FA0D9),    // Ozeanblau
    surface: Color(0xFFEAF4FA),   // Hellblau
    onSurface: Color(0xFF1D1D25), // Anthrazit
    success: Color(0xFF5AC8FA),
    danger: Color(0xFFEB4D4B),
    focusRing: Color(0xFF4FA0D9),
  );

    static const AppTheme emberForge = AppTheme(
    primary: Color(0xFF7A2E1C),   // Kupferrot
    onPrimary: Colors.white,
    accent: Color(0xFFE76F51),    // Glutorange
    surface: Color(0xFF1E1A17),   // Asche-Schwarz
    onSurface: Color(0xFFF0EAE2), // Beige
    success: Color(0xFFE9C46A),
    danger: Color(0xFFB83227),
    focusRing: Color(0xFFF4A261),
  );

  // NEW THEMES
  static const AppTheme cyberNeon = AppTheme(
    primary: Color(0xFF00FFFF),   // Cyan
    onPrimary: Colors.black,
    accent: Color(0xFFEE00FF),    // Magenta
    surface: Color(0xFF1A1A1A),   // Dark Gray
    onSurface: Colors.white,
    success: Color(0xFF00FF00),
    danger: Color(0xFFFF0000),
    focusRing: Color(0xFF00FFFF),
  );

  static const AppTheme vintagePaper = AppTheme(
    primary: Color(0xFF8B4513),   // Saddle Brown
    onPrimary: Colors.white,
    accent: Color(0xFFD2B48C),    // Tan
    surface: Color(0xFFFDF5E6),   // Old Lace
    onSurface: Color(0xFF36454F), // Charcoal
    success: Color(0xFF6B8E23),
    danger: Color(0xFFDC143C),
    focusRing: Color(0xFFD2B48C),
  );

  static const AppTheme deepForest = AppTheme(
    primary: Color(0xFF228B22),   // Forest Green
    onPrimary: Colors.white,
    accent: Color(0xFFDAA520),    // Goldenrod
    surface: Color(0xFF2F4F4F),   // Dark Slate Gray
    onSurface: Color(0xFFF5F5DC), // Beige
    success: Color(0xFF3CB371),
    danger: Color(0xFFB22222),
    focusRing: Color(0xFFDAA520),
  );

  static AppTheme fromThemeId(String? themeId) {
    switch (themeId) {
      case 'mysticParchment':
        return mysticParchment;
      case 'ruinNoir':
        return ruinNoir;
      case 'forestGuild':
        return forestGuild;
      case 'oceanTwilight':
        return oceanTwilight;
      case 'emberForge':
        return emberForge;
      case 'cyberNeon':
        return cyberNeon;
      case 'vintagePaper':
        return vintagePaper;
      case 'deepForest':
        return deepForest;
      default:
        return mysticParchment; // Default theme
    }
  }

  // NEW: Getter to provide all theme IDs
  static List<String> get allThemeIds => [
    'mysticParchment',
    'ruinNoir',
    'forestGuild',
    'oceanTwilight',
    'emberForge',
    'cyberNeon',
    'vintagePaper',
    'deepForest',
  ];
}
