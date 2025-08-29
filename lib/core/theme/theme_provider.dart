// lib/core/theme/theme_provider.dart

import 'package:flutter/material.dart';
import 'app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  AppTheme _theme = Themes.mysticParchment;

  AppTheme get theme => _theme;

  ThemeData get materialTheme {
    return ThemeData(
      primaryColor: _theme.primary,
      colorScheme: ColorScheme(
        primary: _theme.primary,
        onPrimary: _theme.onPrimary,
        secondary: _theme.accent,
        onSecondary: _theme.onPrimary,
        surface: _theme.surface,
        onSurface: _theme.onSurface,
        error: _theme.danger,
        onError: Colors.white,
        brightness: Brightness.light, // This can be dynamic later
      ),
      scaffoldBackgroundColor: _theme.surface,
      // Define other theme properties here
    );
  }

  void setTheme(AppTheme theme) {
    _theme = theme;
    notifyListeners();
  }
}
