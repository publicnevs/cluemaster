// lib/core/theme/theme_provider.dart

import 'package:flutter/material.dart';
import 'app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  AppTheme _theme = Themes.mysticParchment;

  AppTheme get theme => _theme;

  ThemeData get materialTheme {
    final Brightness brightness = _theme.surface.computeLuminance() > 0.5 ? Brightness.light : Brightness.dark;

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _theme.primary,
        brightness: brightness,
        onSurface: _theme.onSurface,
        onBackground: _theme.onSurface, // Assuming onBackground should match onSurface for text contrast
        onPrimary: _theme.onPrimary,
      ),
      scaffoldBackgroundColor: _theme.surface,

      iconTheme: const IconThemeData(color: Colors.white70),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,                // wirkt auf Titel & Icons
        iconTheme: IconThemeData(color: Colors.white),// Hamburger/Back
        actionsIconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),

      popupMenuTheme: const PopupMenuThemeData(
        color: Color(0xFF1B1D22),
        textStyle: TextStyle(color: Colors.white),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: Color(0xFF14161A),
        surfaceTintColor: Colors.transparent,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: Colors.white70,
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        headlineLarge: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
        bodyMedium: TextStyle(color: Colors.white70),
        bodyLarge: TextStyle(color: Colors.white),
      ),
    );
  }

  void setTheme(AppTheme theme) {
    _theme = theme;
    notifyListeners();
  }
}
