// lib/features/home/hunt_selection_screen.dart

// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:typed_data';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:clue_master/data/models/hunt_progress.dart';
import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart' as nfc_manager;

import '../../core/services/import_export_service.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import '../admin/admin_login_screen.dart';
import '../clue/statistics_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../shared/about_screen.dart';
import 'briefing_screen.dart';
import 'home_screen.dart';

class HuntSelectionScreen extends StatefulWidget {
  const HuntSelectionScreen({super.key});

  @override
  State<HuntSelectionScreen> createState() => _HuntSelectionScreenState();
}

class _HuntSelectionScreenState extends State<HuntSelectionScreen> {
  final _huntRepository = HuntRepository();
  final _importExportService = ImportExportService();
  List<Hunt> _hunts = [];
  Map<String, HuntProgress> _ongoingProgress = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final loadedHunts = await _huntRepository.loadHunts();
    final loadedProgress = await _huntRepository.loadOngoingProgress();
    if (mounted) {
      setState(() {
        _hunts = loadedHunts;
        _ongoingProgress = loadedProgress;
        _isLoading = false;
      });
    }
  }

  void _navigateToGame(Hunt hunt, HuntProgress progress) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: HomeScreen.routeName),
        builder: (_) {
          if (hunt.briefingText != null &&
              hunt.briefingText!.trim().isNotEmpty &&
              progress.startTime == null) {
            return BriefingScreen(hunt: hunt);
          } else {
            return HomeScreen(
              hunt: hunt,
              huntProgress: progress,
            );
          }
        },
      ),
    );
    _loadData();
  }

  void _selectHunt(Hunt hunt) async {
    final savedProgress = _ongoingProgress[hunt.name];

    if (savedProgress != null) {
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Mission fortsetzen?'),
          content: const Text(
              'Du hast bei dieser Mission bereits Fortschritt erzielt. Möchtest du weiterspielen oder von vorne beginnen?'),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.restart_alt),
              onPressed: () => Navigator.pop(context, 'reset'),
              label: const Text('Neu starten'),
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
            ),
            TextButton.icon(
              icon: const Icon(Icons.flight_takeoff),
              onPressed: () => Navigator.pop(context, 'continue'),
              label: const Text('Fortsetzen'),
            ),
          ],
        ),
      );

      if (choice == 'reset') {
        _ongoingProgress.remove(hunt.name);
        await _huntRepository.saveOngoingProgress(_ongoingProgress);
        await _huntRepository.resetHuntProgress(hunt);
        final allHunts = await _huntRepository.loadHunts();
        final freshHunt = allHunts.firstWhere((h) => h.name == hunt.name);
        final newProgress = HuntProgress(
          huntName: freshHunt.name,
          collectedItemIds: Set<String>.from(freshHunt.startingItemIds),
        );
        _navigateToGame(freshHunt, newProgress);
      } else if (choice == 'continue') {
        _navigateToGame(hunt, savedProgress);
      }
    } else {
      final newProgress = HuntProgress(
        huntName: hunt.name,
        collectedItemIds: Set<String>.from(hunt.startingItemIds),
      );
      _navigateToGame(hunt, newProgress);
    }
  }

  Future<void> _importHunt() async {
    final result = await _importExportService.importHunt();
    if (!mounted) return;

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Import abgebrochen.')),
      );
    } else if (result == "ERROR") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fehler: Die Datei konnte nicht importiert werden.'),
            backgroundColor: Colors.red),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Die Mission "$result" wurde erfolgreich importiert.'),
            backgroundColor: Colors.green),
      );
      _loadData();
    }
  }

  void _navigateToAdmin() async {
    final refreshIsNeeded = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
    );

    if (refreshIsNeeded == true && mounted) {
      _loadData();
    }
  }

  Future<void> _startNfcScan(BuildContext context) async {
    bool isAvailable = await nfc_manager.NfcManager.instance.isAvailable();
    if (!isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NFC is not available on this device.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text("Scanning for NFC Tag"),
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text("Hold a tag near the phone..."),
          ],
        ),
      ),
    );

    nfc_manager.NfcManager.instance.startSession(
      pollingOptions: {
        nfc_manager.NfcPollingOption.iso14443,
        nfc_manager.NfcPollingOption.iso15693,
      },
      onDiscovered: (nfc_manager.NfcTag tag) async {
        try {
          // Cast the generic data object to the correct type
          final data = tag.data as Map<String, dynamic>;
          final ndefData = data['ndef'];

          if (ndefData == null || ndefData['cachedMessage'] == null) {
            debugPrint('No NDEF message found on the tag.');
            nfc_manager.NfcManager.instance.stopSession();
            Navigator.of(context, rootNavigator: true).pop();
            return;
          }

          final Map<dynamic, dynamic> cachedMessage = ndefData['cachedMessage'];
          if (cachedMessage['records'] == null || (cachedMessage['records'] as List).isEmpty) {
             debugPrint('No records found in NDEF message.');
            nfc_manager.NfcManager.instance.stopSession();
            Navigator.of(context, rootNavigator: true).pop();
            return;
          }
          
          final Map<dynamic, dynamic> firstRecord = (cachedMessage['records'] as List).first;
          final payloadFromServer = firstRecord['payload'] as List<dynamic>;
          final payload = Uint8List.fromList(payloadFromServer.cast<int>());

          final languageCodeLength = payload[0] & 0x3F;
          final text = utf8.decode(payload.sublist(1 + languageCodeLength));

          nfc_manager.NfcManager.instance.stopSession();
          Navigator.of(context, rootNavigator: true).pop();

          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("NFC Tag Read!"),
              content: Text("Content: $text"),
              actions: [
                TextButton(
                  child: const Text("OK"),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          );
        } catch (e) {
          debugPrint("Error processing NFC tag: $e");
          nfc_manager.NfcManager.instance.stopSession();
          Navigator.of(context, rootNavigator: true).pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AutoSizeText(
          'MISSIONS',
          maxLines: 1,
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.nfc),
            tooltip: 'NFC Test-Scan starten',
            onPressed: () {
              _startNfcScan(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Liste neu laden',
            onPressed: () {
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Liste wurde aktualisiert.'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined),
            tooltip: 'Meine Erfolge',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Über diese App',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Admin-Bereich',
            onPressed: _navigateToAdmin,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hunts.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Keine Missionen verfügbar. Bitte importiere eine .cluemaster Datei.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: _hunts.length,
                  itemBuilder: (context, index) {
                    final hunt = _hunts[index];

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      margin: const EdgeInsets.symmetric(vertical: 6.0),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.2),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        title: Text(hunt.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${hunt.clues.length} Stationen'),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: Colors.white54,
                        ),
                        onTap: () => _selectHunt(hunt),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importHunt,
        label: const Text('Mission importieren'),
        icon: const Icon(Icons.file_download),
      ),
    );
  }
}