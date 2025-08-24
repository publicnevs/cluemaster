// lib/features/admin/admin_hunt_list_screen.dart

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import '../../core/services/import_export_service.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import 'admin_dashboard_screen.dart';
import 'admin_change_password_screen.dart';
import 'admin_hunt_settings_screen.dart';
import 'admin_global_item_list_screen.dart';
import 'admin_ai_generator_screen.dart';

class AdminHuntListScreen extends StatefulWidget {
  const AdminHuntListScreen({super.key});

  @override
  State<AdminHuntListScreen> createState() => _AdminHuntListScreenState();
}

class _AdminHuntListScreenState extends State<AdminHuntListScreen> {
  final _huntRepository = HuntRepository();
  final _importExportService = ImportExportService();
  List<Hunt> _hunts = [];

  @override
  void initState() {
    super.initState();
    _loadHunts();
  }

  Future<void> _loadHunts() async {
    final loadedHunts = await _huntRepository.loadHunts();
    if (mounted) {
      setState(() => _hunts = loadedHunts);
    }
  }

  Future<void> _navigateToHuntSettings(Hunt? hunt) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminHuntSettingsScreen(
          hunt: hunt,
          existingHuntNames: _hunts
              .where((h) => h.name != hunt?.name)
              .map((h) => h.name)
              .toList(),
        ),
      ),
    );

    if (result == true) {
      _loadHunts();
    }
  }

  void _navigateToDashboard(Hunt hunt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminDashboardScreen(hunt: hunt),
      ),
    ).then((_) => _loadHunts());
  }

  Future<void> _deleteHunt(Hunt huntToDelete) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text('Mission löschen?'),
              content: Text(
                  'Möchtest du die Mission "${huntToDelete.name}" wirklich endgültig löschen?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Abbrechen')),
                TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Löschen')),
              ],
            ));

    if (confirm == true) {
      _hunts.removeWhere((hunt) => hunt.name == huntToDelete.name);
      await _huntRepository.saveHunts(_hunts);
      _loadHunts();
    }
  }

  Future<void> _importHunt() async {
    final result = await _importExportService.importHunt();
    if (!mounted) return;

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Import abgebrochen.')),
      );
    } else if (result == "EXISTS") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fehler: Eine Mission mit diesem Namen existiert bereits.'),
            backgroundColor: Colors.orange),
      );
    } else if (result == "ERROR") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fehler: Die Datei konnte nicht importiert werden. Bitte stelle sicher, dass es eine gültige .cluemaster-Datei ist.'),
            backgroundColor: Colors.red),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Die Mission "$result" wurde erfolgreich importiert.'),
            backgroundColor: Colors.green),
      );
      _loadHunts();
    }
  }

  Future<void> _navigateToAiGenerator() async {
    final bool? missionCreated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AdminAiGeneratorScreen()),
    );
    if (missionCreated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Neue KI-Mission wurde zur Liste hinzugefügt!'),
          backgroundColor: Colors.green,
        ),
      );
      _loadHunts();
    }
  }

  Future<void> _exportHuntWithFeedback(Hunt hunt) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${hunt.name}" wird zum Teilen vorbereitet...'),
        duration: const Duration(seconds: 4),
      ),
    );

    try {
      await _importExportService.exportHunt(hunt, context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Exportieren: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(true);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const AutoSizeText(
            'Mission Room',
            maxLines: 1,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.construction_outlined),
              tooltip: 'Globale Werkzeugkiste',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminGlobalItemListScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.lock_outline),
              tooltip: 'Passwort ändern',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AdminChangePasswordScreen()),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: _hunts.isEmpty
                  ? const Center(
                      child: Text('Keine Missionen gefunden. Erstelle eine neue!'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80, top: 8),
                      itemCount: _hunts.length,
                      itemBuilder: (context, index) {
                        final hunt = _hunts[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: InkWell(
                            onTap: () => _navigateToDashboard(hunt),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hunt.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        '${hunt.clues.length} Stationen',
                                        style: TextStyle(
                                            color: Colors.grey[400],
                                            fontSize: 14),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        icon: const Icon(Icons.share, color: Colors.blue),
                                        tooltip: 'Mission teilen/exportieren',
                                        onPressed: () => _exportHuntWithFeedback(hunt),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.settings),
                                        tooltip: 'Missions-Einstellungen',
                                        onPressed: () => _navigateToHuntSettings(hunt),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        tooltip: 'Stationen bearbeiten',
                                        onPressed: () => _navigateToDashboard(hunt),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        tooltip: 'Mission löschen',
                                        onPressed: () => _deleteHunt(hunt),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'new') {
              _navigateToHuntSettings(null);
            } else if (value == 'import') {
              _importHunt();
            } else if (value == 'ai') {
              _navigateToAiGenerator();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'new',
              child: ListTile(
                leading: Icon(Icons.add),
                title: Text('Neue Mission erstellen'),
              ),
            ),
            const PopupMenuItem<String>(
              value: 'import',
              child: ListTile(
                leading: Icon(Icons.file_download),
                title: Text('Mission importieren'),
              ),
            ),
            const PopupMenuItem<String>(
              value: 'ai',
              child: ListTile(
                leading: Icon(Icons.auto_awesome),
                title: Text('KI-Mission erstellen'),
              ),
            ),
          ],
          child: FloatingActionButton.extended(
            onPressed: null,
            label: const Text('Hinzufügen'),
            icon: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}