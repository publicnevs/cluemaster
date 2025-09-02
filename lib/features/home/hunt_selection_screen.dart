// lib/features/home/hunt_selection_screen.dart

// ignore_for_file: use_build_context_synchronously

import 'dart:io' show Platform; // Für die Abfrage des Betriebssystems (Windows, etc.)
import 'package:flutter/foundation.dart' show kIsWeb; // Für die generelle Web-Abfrage
import '../admin/admin_editor_screen.dart'; // Unser neuer Screen
import 'package:auto_size_text/auto_size_text.dart';
import 'package:clue_master/core/theme/app_theme.dart';
import 'package:clue_master/core/theme/theme_provider.dart';
import 'package:clue_master/data/models/hunt_progress.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../admin/state/desktop_editor_provider.dart';
import '../admin/desktop_editor_screen.dart';

import '../../core/services/import_export_service.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import 'home_screen.dart';
import '../admin/admin_login_screen.dart';
import 'briefing_screen.dart';
import '../clue/statistics_screen.dart';
import '../shared/about_screen.dart';
import 'package:clue_master/features/shared/widgets/app_button.dart';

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
    final theme = Themes.fromThemeId(hunt.themeId);
    Provider.of<ThemeProvider>(context, listen: false).setMissionTheme(theme);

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
    // WICHTIG: NACH RÜCKKEHR DAS MISSION-THEME LÖSCHEN
    Provider.of<ThemeProvider>(context, listen: false).clearMissionTheme();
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
            AppButton(
              onPressed: () => Navigator.pop(context, 'continue'),
              variant: AppButtonVariant.tertiary,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.restart_alt),
                  SizedBox(width: 8),
                  Text('Fortsetzen'),
                ],
              ),
            ),
            const SizedBox(width: 8), // Add spacing
            AppButton(
              onPressed: () => Navigator.pop(context, 'reset'),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.flight_takeoff),
                  SizedBox(width: 8),
                  Text('Neu starten'),
                ],
              ),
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
            content: Text('Die Mission "$result" wurde erfolgreich importiert.'),
            backgroundColor: Colors.green),
      );
      _loadData();
    }
  }

    void _navigateToAdmin() async {
  // Plattform-Prüfung
  if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
    // Auf Desktop: Navigiere zum neuen Desktop-Editor mit seinem Provider
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (context) => DesktopEditorProvider(),
          child: const DesktopEditorScreen(),
        ),
      ),
    );
  } else {
    // Auf Mobile: Navigiere zum Admin-Login-Screen
    final refreshIsNeeded = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
    );

    if (refreshIsNeeded == true && mounted) {
      _loadData();
    }
  }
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
            icon: Icon(
              Provider.of<ThemeProvider>(context).currentGlobalThemeMode == GlobalThemeMode.light
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            tooltip: 'Helles/Dunkles Design wechseln',
            onPressed: () {
              Provider.of<ThemeProvider>(context, listen: false).toggleGlobalTheme();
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
                          backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(51),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(hunt.displayName ?? hunt.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            // KORREKTUR: Wir verwenden eine explizite Farbe mit leichter Transparenz
                            // statt der Standard-Textfarbe für 'bodySmall', um die Lesbarkeit
                            // in hellen und dunklen Themes zu gewährleisten.
                            Text(
                              '${hunt.clues.length} Stationen',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withAlpha(178),
                              ),
                            ),
                          ],
                        ),
                        subtitle: null, // Remove the default subtitle
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: Colors.white54,
                        ),
                        onTap: () => _selectHunt(hunt),
                      ),
                    );
                  },
                ),
      floatingActionButton: AppButton(
        onPressed: _importHunt,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.file_download),
            SizedBox(width: 8),
            Text('Mission importieren'),
          ],
        ),
      ),
    );
  }
}

