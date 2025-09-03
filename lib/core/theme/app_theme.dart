// lib/core/theme/app_theme.dart  (fixed)
// - adds missing import for SystemUiOverlayStyle
// - uses CardThemeData with named params (no positional args)
// - keeps dark headlines/icons via onSurface

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Definiert eine benutzerdefinierte Farbpalette für ein App-Theme.
///
/// Diese Klasse kapselt die Kernfarben, die zur Gestaltung der Benutzeroberfläche
/// verwendet werden. Anstatt `ThemeData` direkt zu erstellen, ermöglicht diese
/// Klasse eine abstraktere Definition von Theming-Konzepten, die dann mit
/// der `toThemeData` Erweiterung in ein konkretes [ThemeData]-Objekt
/// umgewandelt werden können.
class AppTheme {
  /// Die primäre Farbe, typischerweise für wichtige UI-Elemente wie Buttons
  /// und aktive Indikatoren verwendet.
  final Color primary;

  /// Eine Farbe, die auf der primären Farbe gut lesbar ist (z. B. Text in einem Button).
  final Color onPrimary;

  /// Die Akzentfarbe, die für sekundäre UI-Elemente oder zur Hervorhebung
  /// von Aktionen verwendet wird.
  final Color accent;

  /// Die Farbe der meisten Oberflächen wie Hintergründe und Karten.
  final Color surface;

  /// Eine Farbe, die auf der Oberflächenfarbe gut lesbar ist (z. B. normaler Text).
  final Color onSurface;

  /// Eine Farbe zur Kennzeichnung von Erfolgszuständen.
  final Color success;

  /// Eine Farbe zur Kennzeichnung von Fehler- oder Gefahrenzuständen.
  final Color danger;

  /// Eine Farbe für den Fokusring, um die Barrierefreiheit zu verbessern.
  final Color focusRing;

  /// Erstellt eine neue Instanz von `AppTheme`.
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

/// Eine Erweiterung für die [AppTheme]-Klasse, um sie in ein Flutter [ThemeData]-Objekt umzuwandeln.
extension AppThemeToThemeData on AppTheme {
  /// Konvertiert dieses `AppTheme`-Objekt in ein `ThemeData`-Objekt.
  ///
  /// Diese Methode erstellt ein vollständiges `ThemeData` unter Verwendung der
  /// in diesem `AppTheme` definierten Farben. Sie konfiguriert dynamisch die
  /// Helligkeit, das Farbschema, die Text-Themes und die Stile für verschiedene
  /// Widgets wie Buttons, Eingabefelder und Karten.
  ThemeData toThemeData() {
    // Die Helligkeit (hell/dunkel) wird dynamisch aus der Oberflächenfarbe abgeleitet,
    // um sicherzustellen, dass System-UI-Elemente (wie die Statusleiste) korrekt angezeigt werden.
    final Brightness brightness = ThemeData.estimateBrightnessForColor(surface);

    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: accent,
      onSecondary: _bestOn(accent, fallbackDark: true),
      surface: surface,
      onSurface: onSurface,
      background: surface,
      onBackground: onSurface,
      error: danger,
      onError: Colors.white,
      tertiary: accent,
      onTertiary: _bestOn(accent, fallbackDark: true),
      outline: onSurface.withOpacity(0.35),
      shadow: Colors.black54,
      scrim: Colors.black54,
      inverseSurface: const Color(0xFF111827),
      onInverseSurface: Colors.white,
      inversePrimary: primary,
      surfaceContainerHighest: surface,
      surfaceContainerHigh: surface,
      surfaceContainer: surface,
      surfaceContainerLow: surface,
      surfaceContainerLowest: surface,
    );

    // Das Basis-TextTheme wird entsprechend der Helligkeit (hell oder dunkel) ausgewählt
    // und mit den benutzerdefinierten Oberflächenfarben versehen.
    final TextTheme textTheme =
        (brightness == Brightness.light ? ThemeData.light() : ThemeData.dark())
            .textTheme
            .apply(
              bodyColor: onSurface,
              displayColor: onSurface,
            )
            .copyWith(
              headlineLarge: TextStyle(
                  color: onSurface,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2),
              headlineMedium: TextStyle(
                  color: onSurface,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1),
              titleLarge:
                  TextStyle(color: onSurface, fontWeight: FontWeight.w600),
              labelLarge: const TextStyle(fontWeight: FontWeight.w600),
            );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      canvasColor: surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: onSurface),
        actionsIconTheme: IconThemeData(color: onSurface),
        // Die System-UI-Overlays (z.B. Statusleisten-Icons) passen sich dynamisch an.
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness:
              brightness == Brightness.light ? Brightness.dark : Brightness.light,
          statusBarBrightness: brightness,
        ),
      ),
      iconTheme: IconThemeData(color: onSurface),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 1.5,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: _bestOn(accent),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            _mix(surface, onSurface, 0.08), // Angepasst für besseren Kontrast
        labelStyle: TextStyle(color: onSurface.withOpacity(0.9)),
        hintStyle: TextStyle(color: onSurface.withOpacity(0.6)),
        prefixIconColor: onSurface,
        suffixIconColor: onSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: onSurface.withOpacity(0.35), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: danger, width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        color: _mix(surface, onSurface, 0.03), // Leichte Tönung für Karten
        elevation: 0.8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: onSurface.withOpacity(0.12)),
        ),
        margin: const EdgeInsets.all(8),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: _mix(surface, onSurface, 0.06),
        labelStyle: TextStyle(color: onSurface),
        selectedColor: accent,
        secondarySelectedColor: accent,
        side: BorderSide(color: onSurface.withOpacity(0.25)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerColor: onSurface.withOpacity(0.2),
      focusColor: focusRing,
      highlightColor: focusRing.withOpacity(0.12),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}

/// Bestimmt die beste Kontrastfarbe (schwarz oder weiß) für eine gegebene Hintergrundfarbe.
///
/// Diese Funktion berechnet die Luminanz der Hintergrundfarbe `bg` und gibt
/// eine gut lesbare Vordergrundfarbe zurück.
///
/// - [bg]: Die Hintergrundfarbe.
/// - [fallbackDark]: Wenn die Luminanz in einem mittleren Bereich liegt, wird
///   standardmäßig Weiß zurückgegeben. Wenn `fallbackDark` auf `true` gesetzt ist,
///   wird stattdessen Schwarz zurückgegeben.
Color _bestOn(Color bg, {bool fallbackDark = false}) {
  final double l = bg.computeLuminance();
  if (l > 0.55) return Colors.black87;
  if (l < 0.24) return Colors.white;
  return fallbackDark ? Colors.black87 : Colors.white;
}

/// Mischt zwei Farben linear.
///
/// - [a]: Die erste Farbe.
/// - [b]: Die zweite Farbe.
/// - [t]: Der Mischfaktor. Ein Wert von `0.0` gibt Farbe `a` zurück,
///   ein Wert von `1.0` gibt Farbe `b` zurück.
Color _mix(Color a, Color b, double t) {
  return Color.fromARGB(
    (a.alpha + (b.alpha - a.alpha) * t).round(),
    (a.red + (b.red - a.red) * t).round(),
    (a.green + (b.green - a.green) * t).round(),
    (a.blue + (b.blue - a.blue) * t).round(),
  );
}

/// Eine Utility-Klasse, die eine Sammlung von vordefinierten [AppTheme]-Instanzen bereitstellt.
///
/// Diese Klasse enthält statische Konstanten für verschiedene Themes, die in der
/// App verwendet werden können. Sie bietet auch Hilfsmethoden, um ein Theme
-/// anhand seiner ID abzurufen oder eine Liste aller verfügbaren Theme-IDs zu erhalten.
class Themes {
  /// Ein geheimnisvolles, altes Pergament-Theme.
  static const AppTheme mysticParchment = AppTheme(
    primary: Color(0xFF6D5E46),
    onPrimary: Color.fromARGB(255, 213, 210, 210),
    accent: Color(0xFFC8AD6A),
    surface: Color(0xFFF5EEE3),
    onSurface: Color(0xFF1C1A16),
    success: Color(0xFF3BAF7A),
    danger: Color(0xFFD14D43),
    focusRing: Color(0xFFE8DDBF),
  );

  /// Ein dunkles, verfallenes Ruinen-Theme.
  static const AppTheme ruinNoir = AppTheme(
    primary: Color(0xFF2E3A3F),
    onPrimary: Colors.white,
    accent: Color(0xFF4CC38A),
    surface: Color(0xFF0F1115),
    onSurface: Color(0xFFE6E9EE),
    success: Color(0xFF4CC38A),
    danger: Color(0xFFE45757),
    focusRing: Color(0xFF94F9C1),
  );

  /// Ein natürliches Waldgilden-Theme.
  static const AppTheme forestGuild = AppTheme(
    primary: Color(0xFF285C4D),
    onPrimary: Colors.white,
    accent: Color(0xFF9BC196),
    surface: Color(0xFFFAFAF7),
    onSurface: Color(0xFF1D2523),
    success: Color(0xFF3BAF7A),
    danger: Color(0xFFD14D43),
    focusRing: Color(0xFF9BC196),
  );

  /// Ein tiefes, dämmeriges Ozean-Theme.
  static const AppTheme oceanTwilight = AppTheme(
    primary: Color(0xFF4FA0D9), // Helles Blau als Haupt-Aktionsfarbe
    onPrimary: Colors.black,
    accent: Color(0xFF1B2D4F), // Dunkles Blau als Akzent
    surface: Color(
        0xFF0A192F), // KORRIGIERT: Ein schöner, dunkler Blauton für den Hintergrund
    onSurface:
        Color(0xFFE6E9EE), // KORRIGIERT: Helle Schrift für den dunklen Grund
    success: Color(0xFF5AC8FA),
    danger: Color(0xFFEB4D4B),
    focusRing: Color(0xFF4FA0D9),
  );

  /// Ein warmes, schmiedefeuer-inspiriertes Theme.
  static const AppTheme emberForge = AppTheme(
    primary: Color(0xFF7A2E1C),
    onPrimary: Colors.white,
    accent: Color(0xFFE76F51),
    surface: Color(0xFF1E1A17),
    onSurface: Color(0xFFF0EAE2),
    success: Color(0xFFE9C46A),
    danger: Color(0xFFB83227),
    focusRing: Color(0xFFF4A261),
  );

  /// Ein futuristisches Cyber-Neon-Theme.
  static const AppTheme cyberNeon = AppTheme(
    primary: Color(0xFF00FFFF),
    onPrimary: Colors.black,
    accent: Color(0xFFEE00FF),
    surface: Color(0xFF1A1A1A),
    onSurface: Colors.white,
    success: Color(0xFF00FF00),
    danger: Color(0xFFFF0000),
    focusRing: Color(0xFF00FFFF),
  );

  /// Ein klassisches Vintage-Papier-Theme.
  static const AppTheme vintagePaper = AppTheme(
    primary: Color(0xFF8B4513),
    onPrimary: Colors.white,
    accent: Color(0xFFD2B48C),
    surface: Color(0xFFFDF5E6),
    onSurface: Color(0xFF36454F),
    success: Color(0xFF6B8E23),
    danger: Color(0xFFDC143C),
    focusRing: Color(0xFFD2B48C),
  );

  /// Ein tiefes, dunkles Wald-Theme.
  static const AppTheme deepForest = AppTheme(
    primary: Color(0xFF228B22),
    onPrimary: Colors.white,
    accent: Color(0xFFDAA520),
    surface: Color(0xFF2F4F4F),
    onSurface: Color(0xFFF5F5DC),
    success: Color(0xFF3CB371),
    danger: Color(0xFFB22222),
    focusRing: Color(0xFFDAA520),
  );

  /// Gibt ein [AppTheme] basierend auf einer `themeId` zurück.
  ///
  /// Wenn die `themeId` null oder ungültig ist, wird [mysticParchment] als
  /// Standard-Theme zurückgegeben.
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
        return mysticParchment;
    }
  }

  /// Gibt eine Liste aller verfügbaren Theme-IDs zurück.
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

  /// Erstellt ein `ThemeData`-Objekt direkt aus einer `themeId`.
  ///
  /// Dies ist eine bequeme Methode, die `fromThemeId` und `toThemeData` kombiniert.
  static ThemeData themeDataFromId(String? themeId) =>
      fromThemeId(themeId).toThemeData();
}
