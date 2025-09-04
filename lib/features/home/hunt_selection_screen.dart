// lib/features/home/hunt_selection_screen.dart

// ignore_for_file: use_build_context_synchronously

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:clue_master/core/theme/app_theme.dart';
import 'package:clue_master/core/theme/theme_provider.dart';
import 'package:clue_master/data/models/hunt_progress.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../admin/state/desktop_editor_provider.dart';
import '../admin/desktop_editor_screen.dart';

import '../../core/services/import_export_service.dart';
import '../../core/services/api_service.dart';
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
  final _importExportService = ImportExportService();
  final _apiService = ApiService();
  final _huntRepository = HuntRepository(); // Repository für lokale Missionen
  late Future<List<Hunt>> _missionsFuture;
  Map<String, HuntProgress> _ongoingProgress = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _missionsFuture = _loadMissionsWithFallback();
    });
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final loadedProgress = await _huntRepository.loadOngoingProgress();
    if (mounted) {
      setState(() {
        _ongoingProgress = loadedProgress;
      });
    }
  }

  Future<List<Hunt>> _loadMissionsWithFallback() async {
    try {
      // 1. Versuche, die Liste der Missions-Dateinamen vom Server zu holen
      final missionFiles = await _apiService.getMissionList();
      if (missionFiles.isNotEmpty) {
        // 2. Wenn erfolgreich, lade die Details für jede Mission
        final missions = <Hunt>[];
        for (var missionData in missionFiles) {
          final fileName = missionData['filename'] as String;
          final huntDetails = await _apiService.getMissionDetails(fileName);
          missions.add(huntDetails);
        }
        return missions;
      } else {
        // 3a. Wenn die Server-Liste leer ist, lade die lokalen Missionen
        return await _huntRepository.loadHunts();
      }
    } catch (e) {
      // 3b. Wenn ein Fehler auftritt (z.B. keine Verbindung), lade ebenfalls die lokalen Missionen
      debugPrint("Server-Fehler, lade lokale Missionen: $e");
      return await _huntRepository.loadHunts();
    }
  }


  void _selectAndStartHunt(Hunt hunt) async {
     final savedProgress = _ongoingProgress[hunt.name];

    if (savedProgress != null) {
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Mission fortsetzen?'),
          content: const Text(
              'Du hast bei dieser Mission bereits Fortschritt erzielt. Möchtest du weiterspielen oder von vorne beginnen?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'reset'),
              child: const Text('Neu starten'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, 'continue'),
              child: const Text('Fortsetzen'),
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
    
    Provider.of<ThemeProvider>(context, listen: false).clearMissionTheme();
    _loadData(); // Lade Daten neu, wenn du zurückkehrst
  }

  Future<void> _importHunt() async {
    final result = await _importExportService.importHunt();
    if (!mounted) return;

    if (result != null && result != "ERROR") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Die Mission "$result" wurde erfolgreich importiert.'),
            backgroundColor: Colors.green),
      );
      _loadData();
    }
  }

  void _navigateToAdmin() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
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
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
      );
      _loadData();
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
            onPressed: _loadData,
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
      body: FutureBuilder<List<Hunt>>(
        future: _missionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 60, color: Colors.redAccent),
                    const SizedBox(height: 16),
                    Text(
                      'Fehler beim Laden der Missionen',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            );
          }
          
          final missions = snapshot.data ?? [];

          if (missions.isEmpty) {
            return const Center(child: Text('Keine Missionen gefunden.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: missions.length,
            itemBuilder: (context, index) {
              final hunt = missions[index];
              final hasProgress = _ongoingProgress.containsKey(hunt.name);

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
                  title: Text(hunt.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${hunt.clues.length} Stationen'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasProgress)
                        const Tooltip(
                          message: 'Fortschritt vorhanden',
                          child: Icon(Icons.play_circle_outline, color: Colors.greenAccent),
                        ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right, color: Colors.white54),
                    ],
                  ),
                  onTap: () => _selectAndStartHunt(hunt),
                ),
              );
            },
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

