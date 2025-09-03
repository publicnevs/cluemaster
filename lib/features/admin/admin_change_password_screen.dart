// lib/features/admin/admin_change_password_screen.dart

import 'package:flutter/material.dart';
import '../../data/repositories/settings_repository.dart';

/// Ein Bildschirm, der es Administratoren ermöglicht, ihr Passwort zu ändern.
///
/// Dieser Bildschirm enthält ein Formular zur Eingabe des aktuellen Passworts
/// und des neuen Passworts (mit Bestätigung). Er validiert die Eingaben und
/// interagiert mit dem [SettingsRepository], um das Passwort zu aktualisieren.
class AdminChangePasswordScreen extends StatefulWidget {
  /// Erstellt eine Instanz von [AdminChangePasswordScreen].
  const AdminChangePasswordScreen({super.key});

  @override
  State<AdminChangePasswordScreen> createState() =>
      _AdminChangePasswordScreenState();
}

class _AdminChangePasswordScreenState
    extends State<AdminChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _settingsRepository = SettingsRepository();

  /// Versucht, das Admin-Passwort zu ändern.
  ///
  /// 1. Validiert die Formularfelder.
  /// 2. Überprüft, ob das eingegebene aktuelle Passwort mit dem gespeicherten übereinstimmt.
  /// 3. Speichert das neue Passwort, wenn alle Prüfungen erfolgreich sind.
  /// 4. Zeigt eine Erfolgs- oder Fehlermeldung an und navigiert zurück.
  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final storedPassword = await _settingsRepository.loadAdminPassword();
    final currentPassword = _currentPasswordController.text.trim();

    if (currentPassword != storedPassword) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Das aktuelle Passwort ist nicht korrekt.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await _settingsRepository
        .saveAdminPassword(_newPasswordController.text.trim());

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Passwort erfolgreich geändert!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin-Passwort ändern')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _currentPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Aktuelles Passwort'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Bitte gib das aktuelle Passwort ein.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Neues Passwort'),
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Das Passwort muss mindestens 6 Zeichen lang sein.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: 'Neues Passwort bestätigen'),
              validator: (value) {
                if (value != _newPasswordController.text) {
                  return 'Die Passwörter stimmen nicht überein.';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _changePassword,
              child: const Text('Passwort speichern'),
            ),
          ],
        ),
      ),
    );
  }
}