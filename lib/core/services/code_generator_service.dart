// lib/core/services/code_generator_service.dart

import 'dart:math';

/// Ein Service zur Generierung von einzigartigen, zufälligen Codes für Stationen.
///
/// Diese Klasse stellt statische Methoden zur Verfügung, um sicherzustellen,
/// dass jeder generierte Code innerhalb einer gegebenen Menge von Codes
/// einzigartig ist.
class CodeGeneratorService {
  /// Die Zeichen, die für die Code-Generierung verwendet werden (alphanumerisch, Großbuchstaben).
  static const String _chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  static final Random _rnd = Random();

  /// Generiert einen einzigartigen 6-stelligen alphanumerischen Code.
  ///
  /// Die Methode erstellt einen zufälligen Code und überprüft ihn gegen eine
  /// Liste von bereits existierenden Codes, um Duplikate zu vermeiden.
  /// Sollte eine Kollision auftreten (d.h. der generierte Code existiert bereits),
  /// wird der Vorgang wiederholt, bis ein einzigartiger Code gefunden wird.
  ///
  /// - [existingCodes]: Eine Liste von Strings, die alle bereits vergebenen
  ///   Codes enthält.
  ///
  /// Gibt einen einzigartigen 6-stelligen Code als [String] zurück.
  static String generateUniqueCode(List<String> existingCodes) {
    String code;
    do {
      code = String.fromCharCodes(Iterable.generate(
        6,
        (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length)),
      ));
    } while (existingCodes.contains(code));
    return code;
  }
}
