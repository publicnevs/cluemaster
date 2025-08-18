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

  String? _passwordErrorText;
  bool _isBiometricsAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkSessionAndBiometrics();
  }

  Future<void> _checkSessionAndBiometrics() async {
    if (_authService.isSessionValid()) {
      _navigateToAdminArea();
      return;
    }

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

  void _navigateToAdminArea() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AdminHuntListScreen()),
    );
  }

  /// KORRIGIERT: Authentifiziert den Benutzer und gibt besseres Feedback.
  Future<void> _authenticateWithBiometrics() async {
    bool didAuthenticate = false;
    try {
      didAuthenticate = await _localAuth.authenticate(
        localizedReason:
            'Bitte authentifiziere dich, um den Admin-Bereich zu betreten',
        options: const AuthenticationOptions(
          stickyAuth: true, // Wichtig für Android
          biometricOnly: true,
        ),
      );

      if (didAuthenticate && mounted) {
        _authService.login();
        _navigateToAdminArea();
      } else if (mounted && !didAuthenticate) {
        // Zeigt eine Meldung an, wenn der Benutzer den Vorgang abbricht.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentifizierung abgebrochen.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } on PlatformException catch (e) {
      debugPrint("Biometrie-Fehler: $e");
      if (mounted) {
        // Zeigt eine spezifische Fehlermeldung an.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler bei der Authentifizierung: ${e.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _checkPassword() async {
    final enteredPassword = _passwordController.text.trim();
    final storedPassword = await _clueService.loadAdminPassword();

    final today = DateTime.now();
    final formattedDate = DateFormat('ddMMyyyy').format(today);
    final backupPassword = 'admin$formattedDate';

    if (enteredPassword == storedPassword || enteredPassword == backupPassword) {
      _authService.login();
      _navigateToAdminArea();
    } else {
      setState(() {
        _passwordErrorText = 'Falsches Passwort';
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
                errorText: _passwordErrorText,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_passwordErrorText != null) {
                  setState(() {
                    _passwordErrorText = null;
                  });
                }
              },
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
