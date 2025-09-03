import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';

import 'package:clue_master/core/theme/theme_provider.dart';

import '../../core/services/auth_service.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/hunt_repository.dart';
import '../../data/models/hunt.dart';
import 'admin_hunt_list_screen.dart';
import 'admin_dashboard_screen.dart';

/// Ein Bildschirm für den Admin-Login.
///
/// Bietet die Möglichkeit, sich per Passwort oder, falls verfügbar, per
/// biometrischer Authentifizierung (z.B. Fingerabdruck) anzumelden.
/// Unterstützt auch das direkte Öffnen einer bestimmten Jagd nach dem Login.
class AdminLoginScreen extends StatefulWidget {
  /// Optional: Der Name der Jagd, die nach erfolgreichem Login direkt
  /// geöffnet werden soll (für Deep-Linking).
  final String? targetHuntName;

  /// Erstellt eine Instanz von [AdminLoginScreen].
  const AdminLoginScreen({super.key, this.targetHuntName});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final _settingsRepository = SettingsRepository();
  final AuthService _authService = AuthService();
  final LocalAuthentication _localAuth = LocalAuthentication();
  final HuntRepository _huntRepository = HuntRepository();

  String? _passwordErrorText;
  bool _isBiometricsAvailable = false;
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    _checkSessionAndBiometrics();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  /// Überprüft, ob eine gültige Admin-Sitzung besteht und ob Biometrie verfügbar ist.
  ///
  /// Wenn eine Sitzung gültig ist, wird direkt zum Admin-Bereich navigiert.
  /// Andernfalls wird geprüft, ob das Gerät Biometrie unterstützt.
  Future<void> _checkSessionAndBiometrics() async {
    if (_authService.isSessionValid()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _navigateToAdminArea();
        }
      });
      return;
    }

    try {
      final bool supported = await _localAuth.isDeviceSupported();
      final bool canCheck = await _localAuth.canCheckBiometrics;
      if (!mounted) return;
      setState(() {
        _isBiometricsAvailable = supported && canCheck;
      });
    } catch (e) {
      debugPrint("Fehler bei Biometrie-Prüfung: $e");
    }
  }

  /// Navigiert zum Admin-Bereich.
  ///
  /// Ersetzt den Login-Bildschirm durch den [AdminHuntListScreen]. Wenn eine
  /// [targetHuntName] angegeben wurde, wird versucht, diese Jagd zu laden und
  /// direkt zum [AdminDashboardScreen] für diese Jagd zu navigieren.
  Future<void> _navigateToAdminArea() async {
    final String? targetName = widget.targetHuntName?.trim();
    Hunt? targetHunt;

    try {
      if (targetName != null && targetName.isNotEmpty) {
        final List<Hunt> hunts = await _huntRepository.loadHunts();
        if (hunts.isNotEmpty) {
          targetHunt = hunts.firstWhere(
            (h) => h.name.toLowerCase() == targetName.toLowerCase(),
            orElse: () => null as Hunt,
          );
        }
      }
    } catch (e) {
      debugPrint('Konnte Ziel-Hunt für "$targetName" nicht laden: $e');
    }

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
          builder: (_) => AdminHuntListScreen(huntToAutoOpen: targetHunt)),
    );
  }

  /// Versucht, den Benutzer per Biometrie zu authentifizieren.
  Future<void> _authenticateWithBiometrics() async {
    if (_isAuthenticating) return;
    setState(() => _isAuthenticating = true);

    try {
      final didAuthenticate = await _localAuth.authenticate(
        localizedReason:
            'Bitte authentifiziere dich, um den Admin-Bereich zu betreten',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
          useErrorDialogs: true,
          sensitiveTransaction: true,
        ),
      );

      if (!mounted) return;

      if (didAuthenticate) {
        _authService.login();
        await _navigateToAdminArea();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentifizierung abgebrochen.'),
          ),
        );
      }
    } on PlatformException catch (e) {
      debugPrint("Biometrie-Fehler: $e");
      if (mounted) {
        final msg = switch (e.code) {
          'LockedOut' => 'Zu viele Versuche. Bitte später erneut versuchen.',
          'PermanentlyLockedOut' =>
            'Biometrie dauerhaft gesperrt. Bitte Geräte-PIN verwenden.',
          _ => 'Fehler bei der Authentifizierung: ${e.message}',
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    } finally {
      if (mounted) setState(() => _isAuthenticating = false);
    }
  }

  /// Überprüft das eingegebene Passwort gegen das gespeicherte Passwort.
  ///
  /// Enthält auch ein Fallback-Passwort für Entwicklungszwecke.
  Future<void> _checkPassword() async {
    final enteredPassword = _passwordController.text.trim();
    final storedPassword = await _settingsRepository.loadAdminPassword();

    // Fallback-Passwort für den Notfall
    final today = DateTime.now();
    final formattedDate = DateFormat('ddMMyyyy').format(today);
    final backupPassword = 'admin$formattedDate';

    final ok = (enteredPassword.isNotEmpty) &&
        (enteredPassword == storedPassword || enteredPassword == backupPassword);

    if (ok) {
      _authService.login();
      await _navigateToAdminArea();
    } else {
      if (!mounted) return;
      setState(() {
        _passwordErrorText = 'Falsches Passwort';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Passwort eingeben',
                errorText: _passwordErrorText,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_passwordErrorText != null) {
                  setState(() => _passwordErrorText = null);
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
                onPressed: _isAuthenticating ? null : _authenticateWithBiometrics,
                icon: const Icon(Icons.fingerprint),
                label: Text(_isAuthenticating
                    ? 'Prüfe Fingerabdruck...'
                    : 'Mit Fingerabdruck einloggen'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: theme.colorScheme.primary,
                  side: BorderSide(color: theme.colorScheme.primary.withAlpha(128)),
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
