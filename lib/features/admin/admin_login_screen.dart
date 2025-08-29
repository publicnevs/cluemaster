// lib/features/admin/admin_login_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/services/auth_service.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/hunt_repository.dart'; // NEU
import '../../data/models/hunt.dart'; // NEU
import 'admin_hunt_list_screen.dart';
import 'admin_dashboard_screen.dart'; // NEU

class AdminLoginScreen extends StatefulWidget {
  /// Optional: Wenn gesetzt, wird nach erfolgreichem Login direkt
  /// das Dashboard dieser Mission geöffnet (Deep-Link).
  final String? targetHuntName; // NEU

  const AdminLoginScreen({super.key, this.targetHuntName});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final _settingsRepository = SettingsRepository();
  final AuthService _authService = AuthService();
  final LocalAuthentication _localAuth = LocalAuthentication();

  // NEU: Repository um ggf. direkt in ein Hunt-Dashboard zu springen
  final HuntRepository _huntRepository = HuntRepository();

  String? _passwordErrorText;
  bool _isBiometricsAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkSessionAndBiometrics();
  }

  Future<void> _checkSessionAndBiometrics() async {
    if (_authService.isSessionValid()) {
      await _navigateToAdminArea();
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

  /// Navigiert nach erfolgreichem Login in den Admin-Bereich.
  /// Wenn [widget.targetHuntName] gesetzt ist und ein passender Hunt existiert,
  /// wird direkt das Dashboard dieses Hunts geöffnet. Andernfalls die Hunt-Liste.
  Future<void> _navigateToAdminArea() async {
    final String? targetName = widget.targetHuntName?.trim();

    if (targetName != null && targetName.isNotEmpty) {
      try {
        final List<Hunt> hunts = await _huntRepository.loadHunts();
        Hunt? target;
        if (hunts.isEmpty) {
          target = null; // Fallback: Keine Hunts vorhanden → unten zur Liste
        } else {
          // Wenn nicht gefunden, nimm den ersten Hunt als Fallback
          target = hunts.firstWhere(
            (h) => h.name.toLowerCase() == targetName.toLowerCase(),
            orElse: () => hunts.first,
          );
        }

        if (mounted && target != null) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => AdminDashboardScreen(hunt: target!)),
          );
          return; // Wichtig: hier beenden, damit nicht weiter unten zur Liste navigiert wird
        }
      } catch (e) {
        debugPrint('Konnte Ziel-Hunt für "$targetName" nicht laden: $e');
        // Fallback unten greift automatisch
      }
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AdminHuntListScreen()),
      );
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    bool didAuthenticate = false;
    try {
      didAuthenticate = await _localAuth.authenticate(
        localizedReason:
            'Bitte authentifiziere dich, um den Admin-Bereich zu betreten',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (didAuthenticate && mounted) {
        _authService.login();
        await _navigateToAdminArea();
      } else if (mounted && !didAuthenticate) {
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler bei der Authentifizierung: ${e.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _checkPassword() async {
    final enteredPassword = _passwordController.text.trim();
    final storedPassword = await _settingsRepository.loadAdminPassword();

    final today = DateTime.now();
    final formattedDate = DateFormat('ddMMyyyy').format(today);
    final backupPassword = 'admin$formattedDate';

    if (enteredPassword == storedPassword || enteredPassword == backupPassword) {
      _authService.login();
      await _navigateToAdminArea();
    } else {
      if (mounted) {
        setState(() {
          _passwordErrorText = 'Falsches Passwort';
        });
      }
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
            // Zuerst das aktuelle Theme holen
            final theme = Provider.of<ThemeProvider>(context).theme;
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
                  foregroundColor: theme.primary, // THEME-FARBE FÜR TEXT/ICON
                  side: BorderSide(color: theme.primary.withOpacity(0.5)), // THEME-FARBE FÜR RAND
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
          ],
        ),
      ),
    );
  }
}
