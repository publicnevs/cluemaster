// lib/data/repositories/settings_repository.dart

import 'dart:convert';
import 'dart:io';
import 'package.flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// Ein Repository zur Verwaltung von App-spezifischen Einstellungen, wie z.B. dem Admin-Passwort.
///
/// Diese Klasse kümmert sich um das Lesen und Schreiben von Konfigurationsdaten
/// in eine dedizierte JSON-Datei im Anwendungsverzeichnis.
class SettingsRepository {
  static const String _settingsFileName = 'admin_settings.json';

  /// Lädt das Admin-Passwort aus dem Speicher.
  ///
  /// Versucht, die Einstellungsdatei zu lesen und das Passwort zu extrahieren.
  /// Wenn die Datei nicht existiert oder ein Fehler auftritt, wird ein
  /// Standardpasswort ('admin123') zurückgegeben.
  ///
  /// Gibt das gespeicherte oder das Standard-Passwort als [String] zurück.
  Future<String> loadAdminPassword() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$_settingsFileName');
      if (await file.exists()) {
        final jsonStr = await file.readAsString();
        final Map<String, dynamic> settings = jsonDecode(jsonStr);
        return settings['admin_password'] ?? 'admin123';
      } else {
        // Wenn keine Einstellungsdatei vorhanden ist, wird das Standardpasswort verwendet.
        return 'admin123';
      }
    } catch (e) {
      debugPrint("❌ Fehler beim Laden des Admin-Passworts: $e");
      // Im Fehlerfall wird zur Sicherheit das Standardpasswort zurückgegeben.
      return 'admin123';
    }
  }

  /// Speichert ein neues Admin-Passwort im Speicher.
  ///
  /// Überschreibt die Einstellungsdatei mit dem neuen Passwort.
  ///
  /// - [password]: Das neue Passwort, das gespeichert werden soll.
  Future<void> saveAdminPassword(String password) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_settingsFileName');
    final settings = {'admin_password': password};
    await file.writeAsString(jsonEncode(settings));
    debugPrint("🔑 Admin-Passwort aktualisiert.");
  }
}