// lib/features/admin/admin_login_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/services/auth_service.dart';
import '../../core/services/clue_service.dart';
import 'admin_hunt_list_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final ClueService _clueService = ClueService();
  final AuthService _authService = AuthService();
  final LocalAuthentication _localAuth = LocalAuthentication();

  String? _errorText;
  bool _isBiometricsAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkSessionAndBiometrics();
  }

  /// Prüft, ob eine gültige Session besteht oder Biometrie verfügbar ist.
  Future<void> _checkSessionAndBiometrics() async {
    // 1. Prüfen, ob eine gültige Sitzung besteht (Timeout)
    if (_authService.isSessionValid()) {
      _navigateToAdminArea();
      return; // Direkt weiterleiten, keine weiteren Prüfungen nötig
    }

    // 2. Prüfen, ob Biometrie verfügbar ist
    try {
      final bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      if (mounted) {
        setState(() {
          _isBiometricsAvailable = canCheckBiometrics;
        });
      }
    } catch (e) {
      debugPrint("Fehler bei Biometrie-Prüfung: $e");
    }
  }

  /// Navigiert sicher zum Admin-Bereich.
  void _navigateToAdminArea() {
    // pushReplacement verhindert, dass man zum Login-Screen zurückkehren kann
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AdminHuntListScreen()),
    );
  }

  /// Authentifiziert den Benutzer mit Biometrie (Fingerabdruck).
  Future<void> _authenticateWithBiometrics() async {
    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Bitte authentifiziere dich, um den Admin-Bereich zu betreten',
        options: const AuthenticationOptions(
          stickyAuth: true, // Wichtig für Android
          biometricOnly: true,
        ),
      );

      if (didAuthenticate && mounted) {
        _authService.login(); // Zeitstempel für Timeout setzen
        _navigateToAdminArea();
      }
    } on PlatformException catch (e) {
      debugPrint("Biometrie-Fehler: $e");
      setState(() {
        _errorText = 'Authentifizierung fehlgeschlagen.';
      });
    }
  }

  /// Prüft das eingegebene Passwort.
  void _checkPassword() async {
    final enteredPassword = _passwordController.text.trim();
    final storedPassword = await _clueService.loadAdminPassword();

    // Backup-Passwort für den Notfall
    final today = DateTime.now();
    final formattedDate = DateFormat('ddMMyyyy').format(today);
    final backupPassword = 'admin$formattedDate';

    if (enteredPassword == storedPassword || enteredPassword == backupPassword) {
      _authService.login(); // Zeitstempel für Timeout setzen
      _navigateToAdminArea();
    } else {
      setState(() {
        _errorText = 'Falsches Passwort';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Passwort eingeben',
                errorText: _errorText,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _checkPassword(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _checkPassword,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Einloggen'),
            ),
            const SizedBox(height: 24),
            // Zeigt den Fingerabdruck-Button nur an, wenn verfügbar
            if (_isBiometricsAvailable) ...[
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text('ODER'),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _authenticateWithBiometrics,
                icon: const Icon(Icons.fingerprint),
                label: const Text('Mit Fingerabdruck einloggen'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Colors.white38),
                ),
              ),
            ],
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
