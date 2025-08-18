// lib/core/services/auth_service.dart

import 'package:flutter/foundation.dart';

/// Ein einfacher Service, der den Admin-Login-Status verwaltet.
/// Verwendet das Singleton-Muster, um eine einzige Instanz in der App zu gewährleisten.
class AuthService {
  // Singleton-Implementierung
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  DateTime? _lastLoginTime;

  /// Setzt den Zeitstempel des Logins auf die aktuelle Zeit.
  void login() {
    _lastLoginTime = DateTime.now();
    debugPrint("AuthService: Admin session started at $_lastLoginTime");
  }

  /// Prüft, ob die Admin-Sitzung noch gültig ist (weniger als 5 Minuten alt).
  bool isSessionValid() {
    if (_lastLoginTime == null) {
      return false;
    }
    final bool isValid = DateTime.now().difference(_lastLoginTime!).inMinutes < 5;
    debugPrint("AuthService: Checking session. Valid: $isValid");
    return isValid;
  }
}
