// lib/features/home/hunt_selection_screen.dart
// ignore_for_file: use_build_context_synchronously

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import 'home_screen.dart';
import '../admin/admin_login_screen.dart';
import 'briefing_screen.dart';
import '../clue/statistics_screen.dart';
import '../shared/about_screen.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/models/item.dart';

class HuntSelectionScreen extends StatefulWidget {
  const HuntSelectionScreen({super.key});

  @override
  State<HuntSelectionScreen> createState() => _HuntSelectionScreenState();
}

class _HuntSelectionScreenState extends State<HuntSelectionScreen> {
  final ClueService _clueService = ClueService();
  List<Hunt> _hunts = [];

  // Laufende Spielstände nach Hunt-Name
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

    final loadedHunts = await _clueService.loadHunts();
    final loadedProgress = await _clueService.loadOngoingProgress();

    if (!mounted) return;
    setState(() {
      _hunts = loadedHunts;
      _ongoingProgress = loadedProgress;
      _isLoading = false;
    });
  }

  // ------------------------------------------------------------
  // NEU: Globale Werkzeuge/Info-Items in den Spielstand mergen
  // ------------------------------------------------------------
  Future<HuntProgress> _mergeGlobalItemsIntoProgress(HuntProgress progress) async {
    final List<Item> globalItems = await _clueService.loadGlobalItems();
    if (globalItems.isEmpty) return progress;

    final merged = Set<String>.from(progress.collectedItemIds)
      ..addAll(globalItems.map((i) => i.id));
    progress.collectedItemIds = merged;

    // Lokal zwischenspeichern, damit das Inventar direkt korrekt ist
    _ongoingProgress[progress.huntName] = progress;
    await _clueService.saveOngoingProgress(_ongoingProgress);
    return progress;
  }

  // Öffnet Spiel / Briefing abhängig vom Status
  Future<void> _navigateToGame(Hunt hunt, HuntProgress progress) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: HomeScreen.routeName),
        builder: (_) {
          // Briefing nur beim allerersten Start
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
    // Nach Rückkehr neu laden (falls sich der Fortschritt geändert hat)
    _loadData();
  }

  // Hauptauswahl-Logik (Fortsetzen oder Reset)
  void _selectHunt(Hunt hunt) async {
    final savedProgress = _ongoingProgress[hunt.name];

    if (savedProgress != null) {
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Mission fortsetzen?'),
          content: const Text(
            'Du hast bei dieser Jagd bereits Fortschritt erzielt. Möchtest du weiterspielen oder von vorne beginnen?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'continue'),
              child: const Text('Fortsetzen'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'reset'),
              child: const Text('Neu starten'),
            ),
          ],
        ),
      );

      if (choice == 'reset') {
        // 1) alten Spielstand entfernen & speichern
        _ongoingProgress.remove(hunt.name);
        await _clueService.saveOngoingProgress(_ongoingProgress);
        // 2) Hinweise/Trigger in der Jagd zurücksetzen
        await _clueService.resetHuntProgress(hunt);
        // 3) Hunt frisch aus Storage laden (damit Reset sicher wirkt)
        final allHunts = await _clueService.loadHunts();
        final freshHunt = allHunts.firstWhere((h) => h.name == hunt.name);
        // 4) neuen Progress anlegen
        final newProgress = HuntProgress(
          huntName: freshHunt.name,
          collectedItemIds: Set<String>.from(freshHunt.startingItemIds),
        );
        final merged = await _mergeGlobalItemsIntoProgress(newProgress);
        _navigateToGame(freshHunt, merged);
      } else if (choice == 'continue') {
        final merged = await _mergeGlobalItemsIntoProgress(savedProgress);
        _navigateToGame(hunt, merged);
      }
    } else {
      // Kein Spielstand vorhanden – neues Spiel beginnen
      final newProgress = HuntProgress(
        huntName: hunt.name,
        collectedItemIds: Set<String>.from(hunt.startingItemIds),
      );
      final merged = await _mergeGlobalItemsIntoProgress(newProgress);
      _navigateToGame(hunt, merged);
    }
  }

  Future<void> _importHunt() async {
    final result = await _clueService.importHunt();
    if (!mounted) return;

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Import abgebrochen.')),
      );
    } else if (result == "ERROR") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fehler: Die Datei konnte nicht importiert werden.'),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Die Jagd "$result" wurde erfolgreich importiert.'),
          backgroundColor: Colors.green,
        ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AutoSizeText('Schnitzeljagd auswählen', maxLines: 1),
        actions: [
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
            icon: const Icon(Icons.admin_panel_settings_outlined),
            tooltip: 'Admin',
            onPressed: _navigateToAdmin,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importHunt,
        icon: const Icon(Icons.file_download_outlined),
        label: const Text('Jagd importieren'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (_hunts.isEmpty
              ? const Center(
                  child: Text(
                    'Noch keine Schnitzeljagd gefunden.\nImportiere eine Jagd über den Button unten rechts.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _hunts.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final hunt = _hunts[index];
                    final progress = _ongoingProgress[hunt.name];

                    final hasProgress = progress != null;
                    final title = Text(
                      hunt.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    );

                    return ListTile(
                      leading: CircleAvatar(
                        child: Text('${index + 1}'),
                      ),
                      title: title,
                      subtitle: hasProgress
                          ? const Text('Fortschritt vorhanden – tippe zum Fortsetzen oder Zurücksetzen')
                          : const Text('Noch nicht gestartet'),
                      trailing: Icon(
                        hasProgress ? Icons.play_arrow_rounded : Icons.flight_takeoff_rounded,
                      ),
                      onTap: () => _selectHunt(hunt),
                    );
                  },
                )),
    );
  }
}
