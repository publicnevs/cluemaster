// lib/core/constants.dart

/// Eine Klasse, die globale Konstanten für die Anwendung enthält.
///
/// In dieser Klasse werden Werte gespeichert, die in der gesamten App
/// konsistent bleiben sollen, wie z. B. API-Schlüssel oder Konfigurations-Flags.
/// Die Verwendung einer solchen Klasse hilft, "magische Strings" oder Zahlen
/// im Code zu vermeiden und erleichtert die Verwaltung von globalen Werten.
class AppConstants {
  /// Der API-Schlüssel für den Zugriff auf die Gemini-API.
  ///
  /// **WICHTIG:** Dieser Schlüssel sollte nicht direkt im Code gespeichert werden,
  /// insbesondere wenn der Code in einem öffentlichen Repository versioniert wird.
  /// Stattdessen sollte er aus einer sicheren Quelle geladen werden, z. B. aus
  /// Umgebungsvariablen (`.env`-Datei), die nicht mit versioniert wird.
  ///
  /// TODO: Ersetzen Sie den leeren String durch Ihren tatsächlichen Gemini-API-Schlüssel,
  /// der aus einer sicheren Quelle geladen wird.
  static const String geminiApiKey =
      ''; // TODO: Replace with your actual Gemini API Key
}
