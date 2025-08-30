import 'package:flutter/material.dart';
import 'app_theme.dart';

// Enum für den globalen Hell-/Dunkel-Modus
enum GlobalThemeMode { light, dark }

class ThemeProvider extends ChangeNotifier {
  // --- ZUSTAND ---

  // 1. Zustand für den globalen Modus (Hell/Dunkel)
  GlobalThemeMode _globalThemeMode = GlobalThemeMode.dark;

  // 2. Zustand für das temporär aktive Mission-Theme
  AppTheme? _missionTheme;

  // --- GLOBALE THEMES (für Admin, Auswahl etc.) ---

  // Wir definieren zwei Standard-Themes für den globalen Modus.
  // 'forestGuild' hat einen hellen Hintergrund, 'ruinNoir' einen dunklen.
  final AppTheme _globalLightTheme = Themes.forestGuild;
  final AppTheme _globalDarkTheme = Themes.ruinNoir;

  // --- GETTERS ---

  /// Gibt das aktuell aktive AppTheme-Objekt zurück.
  /// Dies ist entweder das spezifische Mission-Theme oder das globale Theme.
  AppTheme get activeTheme {
    return _missionTheme ??
        (_globalThemeMode == GlobalThemeMode.light
            ? _globalLightTheme
            : _globalDarkTheme);
  }

  /// Der Haupt-Getter, der das finale ThemeData für die App liefert.
  ThemeData get materialTheme {
    return activeTheme.toThemeData();
  }

  /// Ein Getter, um den aktuellen globalen Modus abzufragen (nützlich für den Toggle-Button).
  GlobalThemeMode get currentGlobalThemeMode => _globalThemeMode;

  // --- METHODEN (ACTIONS) ---

  /// Schaltet den globalen Modus um und benachrichtigt die UI.
  void toggleGlobalTheme() {
    _globalThemeMode = _globalThemeMode == GlobalThemeMode.light
        ? GlobalThemeMode.dark
        : GlobalThemeMode.light;
    notifyListeners();
  }

  /// Setzt ein spezifisches Mission-Theme. Dies überschreibt temporär das globale Theme.
  void setMissionTheme(AppTheme theme) {
    if (_missionTheme != theme) {
      _missionTheme = theme;
      notifyListeners();
    }
  }

  /// Entfernt das Mission-Theme und kehrt zum globalen Theme zurück.
  void clearMissionTheme() {
    if (_missionTheme != null) {
      _missionTheme = null;
      notifyListeners();
    }
  }
}

