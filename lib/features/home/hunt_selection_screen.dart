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
  late Future<List<Map<String, dynamic>>> _missionListFuture;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _missionListFuture = _apiService.getMissionList();
  }

  Future<void> _selectAndStartHunt(String missionFileName) async {
    if (_isNavigating) return;

    setState(() {
      _isNavigating = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final hunt = await _apiService.getMissionDetails(missionFileName);
      
      Navigator.pop(context); 

      final newProgress = HuntProgress(
        huntName: hunt.name,
        collectedItemIds: Set<String>.from(hunt.startingItemIds),
      );

      _navigateToGame(hunt, newProgress);

    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Laden der Mission: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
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
    if (mounted) {
      setState(() {
         _missionListFuture = _apiService.getMissionList();
      });
    }
  }

  Future<void> _importHunt() async {
    final result = await _importExportService.importHunt();
    if (!mounted) return;

    if (result == null) {
      // User canceled the picker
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
      setState(() {
        _missionListFuture = _apiService.getMissionList();
      });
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
      if (mounted) {
        setState(() {
          _missionListFuture = _apiService.getMissionList();
        });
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Liste wird aktualisiert...'),
                  duration: Duration(seconds: 1),
                ),
              );
              setState(() {
                _missionListFuture = _apiService.getMissionList();
              });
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
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _missionListFuture,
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
                    const Icon(Icons.wifi_off, size: 60, color: Colors.redAccent),
                    const SizedBox(height: 16),
                    Text(
                      'Verbindung zum Server fehlgeschlagen',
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

          if (snapshot.hasData) {
            final missionFiles = snapshot.data!;

            if (missionFiles.isEmpty) {
              return const Center(child: Text('Keine Missionen auf dem Server gefunden.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: missionFiles.length,
              itemBuilder: (context, index) {
                final missionData = missionFiles[index];
                final missionFileName = missionData['filename'] as String;
                final isLocked = missionData['locked'] as bool;
                final missionDisplayName = missionFileName.replaceAll('.cluemaster', '');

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
                    title: Text(missionDisplayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isLocked)
                          const Tooltip(
                            message: 'Mission wird gerade von einem Admin bearbeitet',
                            child: Icon(Icons.lock_outline, color: Colors.orangeAccent),
                          ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right, color: Colors.white54),
                      ],
                    ),
                    onTap: isLocked ? null : () => _selectAndStartHunt(missionFileName),
                  ),
                );
              },
            );
          }

          return const Center(child: Text('Etwas ist schiefgelaufen.'));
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