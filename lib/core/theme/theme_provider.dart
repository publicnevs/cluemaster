import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Definiert die globalen Theme-Modi für die App.
///
/// Dies wird verwendet, um zwischen einem hellen und einem dunklen Basis-Theme
/// für die allgemeinen Bereiche der App (wie Admin, Einstellungen) zu wechseln.
enum GlobalThemeMode {
  /// Repräsentiert das helle Theme.
  light,

  /// Repräsentiert das dunkle Theme.
  dark,
}

/// Ein [ChangeNotifier], der den Theme-Zustand der Anwendung verwaltet.
///
/// Dieser Provider ermöglicht es, das App-Theme dynamisch zu ändern und
/// zwischen einem globalen Theme (hell/dunkel) und einem spezifischen,
/// temporären "Mission-Theme" zu wechseln. Widgets, die auf Theme-Änderungen
/// reagieren müssen, können diesen Provider abonnieren.
class ThemeProvider extends ChangeNotifier {
  // --- ZUSTAND ---

  /// Der aktuelle globale Theme-Modus (hell oder dunkel).
  GlobalThemeMode _globalThemeMode = GlobalThemeMode.dark;

  /// Das temporär aktive Mission-Theme. Wenn dies `null` ist, wird das
  /// globale Theme basierend auf `_globalThemeMode` verwendet.
  AppTheme? _missionTheme;

  // --- GLOBALE THEMES (für Admin, Auswahl etc.) ---

  /// Das Standard-Theme für den hellen Modus.
  final AppTheme _globalLightTheme = Themes.forestGuild;

  /// Das Standard-Theme für den dunklen Modus.
  final AppTheme _globalDarkTheme = Themes.ruinNoir;

  // --- GETTERS ---

  /// Gibt das aktuell aktive [AppTheme]-Objekt zurück.
  ///
  /// Priorisiert das `_missionTheme`, falls es gesetzt ist. Andernfalls wird
  /// das passende globale Theme basierend auf dem `_globalThemeMode` zurückgegeben.
  AppTheme get activeTheme {
    return _missionTheme ??
        (_globalThemeMode == GlobalThemeMode.light
            ? _globalLightTheme
            : _globalDarkTheme);
  }

  /// Der Haupt-Getter, der das finale [ThemeData] für die App liefert.
  ///
  /// Wandelt das `activeTheme` in ein `ThemeData`-Objekt um, das von der
  /// `MaterialApp` verwendet werden kann.
  ThemeData get materialTheme {
    return activeTheme.toThemeData();
  }

  /// Gibt den aktuellen globalen Theme-Modus zurück.
  ///
  /// Nützlich für UI-Elemente wie einen Toggle-Button, um den aktuellen
  /// Zustand anzuzeigen.
  GlobalThemeMode get currentGlobalThemeMode => _globalThemeMode;

  // --- METHODEN (ACTIONS) ---

  /// Schaltet den globalen Theme-Modus zwischen hell und dunkel um.
  ///
  /// Benachrichtigt alle Listener über die Zustandsänderung, was zu einem
  /// Neuaufbau der entsprechenden UI-Teile führt.
  void toggleGlobalTheme() {
    _globalThemeMode = _globalThemeMode == GlobalThemeMode.light
        ? GlobalThemeMode.dark
        : GlobalThemeMode.light;
    notifyListeners();
  }

  /// Setzt ein spezifisches Mission-Theme.
  ///
  /// Dies überschreibt temporär das globale Theme. Nützlich, um für eine
  /// bestimmte Schnitzeljagd ein thematisch passendes Aussehen zu erzwingen.
  /// Benachrichtigt die Listener nur, wenn sich das Theme tatsächlich ändert.
  ///
  /// - [theme]: Das [AppTheme], das als Mission-Theme gesetzt werden soll.
  void setMissionTheme(AppTheme theme) {
    if (_missionTheme != theme) {
      _missionTheme = theme;
      notifyListeners();
    }
  }

  /// Entfernt das spezifische Mission-Theme und kehrt zum globalen Theme zurück.
  ///
  /// Dies wird typischerweise aufgerufen, wenn eine Mission beendet wird.
  /// Benachrichtigt die Listener nur, wenn zuvor ein Mission-Theme aktiv war.
  void clearMissionTheme() {
    if (_missionTheme != null) {
      _missionTheme = null;
      notifyListeners();
    }
  }
}

