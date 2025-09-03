// lib/core/services/auth_service.dart

import 'package:flutter/foundation.dart';

/// Ein einfacher Service, der den Admin-Login-Status verwaltet.
///
/// Diese Klasse verwendet das Singleton-Muster, um sicherzustellen, dass nur
/// eine einzige Instanz davon in der gesamten Anwendung existiert. Sie ist
/// verantwortlich für die Verwaltung einer einfachen, zeitbasierten Admin-Sitzung.
class AuthService {
  // --- Singleton-Implementierung ---

  /// Die private, statische Instanz der Klasse.
  static final AuthService _instance = AuthService._internal();

  /// Die Factory-Konstruktor, der immer die gleiche [_instance] zurückgibt.
  factory AuthService() => _instance;

  /// Privater interner Konstruktor, der nur einmal aufgerufen wird.
  AuthService._internal();

  // --- Zustandsvariablen ---

  /// Der Zeitstempel des letzten erfolgreichen Admin-Logins.
  ///
  /// Ist `null`, wenn kein Login stattgefunden hat oder die Sitzung
  /// abgelaufen ist.
  DateTime? _lastLoginTime;

  // --- Methoden ---

  /// Registriert einen erfolgreichen Login.
  ///
  /// Setzt den [_lastLoginTime] auf die aktuelle Zeit und markiert damit
  /// den Beginn einer neuen Admin-Sitzung.
  void login() {
    _lastLoginTime = DateTime.now();
    debugPrint("AuthService: Admin session started at $_lastLoginTime");
  }

  /// Prüft, ob die aktuelle Admin-Sitzung noch gültig ist.
  ///
  /// Eine Sitzung gilt als gültig, wenn seit dem letzten Login weniger als
  /// 60 Minuten vergangen sind.
  ///
  /// Gibt `true` zurück, wenn die Sitzung gültig ist, andernfalls `false`.
  bool isSessionValid() {
    if (_lastLoginTime == null) {
      return false;
    }
    // Prüft, ob die Differenz zwischen jetzt und dem Login-Zeitpunkt
    // weniger als 60 Minuten beträgt.
    final bool isValid =
        DateTime.now().difference(_lastLoginTime!).inMinutes < 60;
    debugPrint("AuthService: Checking session. Valid: $isValid");
    return isValid;
  }
}
