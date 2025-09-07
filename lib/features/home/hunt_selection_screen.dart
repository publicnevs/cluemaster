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
  final _huntRepository = HuntRepository();
  
  late Future<Map<String, List<dynamic>>> _missionListFuture;
  Map<String, HuntProgress> _ongoingProgress = {};
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  void _loadData() {
    setState(() {
      _missionListFuture = _fetchMissions();
      _loadProgress();
    });
  }

  Future<void> _loadProgress() async {
    _ongoingProgress = await _huntRepository.loadOngoingProgress();
  }

  // Methode, die sowohl Server- als auch lokale Missionen lädt
  Future<Map<String, List<dynamic>>> _fetchMissions() async {
    Map<String, List<dynamic>> missions = {'server': [], 'local': []};
    try {
      // Versuche, Server-Missionen zu laden
      final serverMissions = await _apiService.getMissionList();
      missions['server'] = serverMissions;
    } catch (e) {
      debugPrint("Server-Fehler, wird ignoriert, da lokale Missionen als Fallback dienen: $e");
      // Fehler wird hier bewusst ignoriert, damit die App nicht abstürzt
    }
    // Lade immer die lokalen Missionen
    final localHunts = await _huntRepository.loadHunts();
    missions['local'] = localHunts.map((hunt) => hunt.name).toList();
    return missions;
  }

  Future<void> _selectAndStartHunt(String missionName, {required bool isLocal}) async {
    if (_isNavigating) return;
    setState(() => _isNavigating = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      Hunt hunt;
      if (isLocal) {
        // Lade die komplette Mission aus dem lokalen Speicher
        final allLocalHunts = await _huntRepository.loadHunts();
        hunt = allLocalHunts.firstWhere((h) => h.name == missionName);
      } else {
        // Lade die Mission vom Server
        hunt = await _apiService.getMissionDetails(missionName);
      }
      
      Navigator.pop(context); 

      final savedProgress = _ongoingProgress[hunt.name];
      if (savedProgress != null) {
        _showContinueOrResetDialog(hunt, savedProgress);
      } else {
        final newProgress = HuntProgress(
          huntName: hunt.name,
          collectedItemIds: Set<String>.from(hunt.startingItemIds),
        );
        _navigateToGame(hunt, newProgress);
      }

    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Laden der Mission: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isNavigating = false);
    }
  }
  
  Future<void> _showContinueOrResetDialog(Hunt hunt, HuntProgress progress) async {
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
        final newProgress = HuntProgress(
          huntName: hunt.name,
          collectedItemIds: Set<String>.from(hunt.startingItemIds),
        );
        _navigateToGame(hunt, newProgress);
      } else if (choice == 'continue') {
        _navigateToGame(hunt, progress);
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
      _loadData();
    }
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
      if (mounted) {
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Liste wird aktualisiert...'),
                  duration: Duration(seconds: 1),
                ),
              );
              _loadData();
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
      body: FutureBuilder<Map<String, List<dynamic>>>(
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
                      'Verbindungsproblem',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.hasData) {
            final serverMissions = snapshot.data?['server'] ?? [];
            final localMissions = snapshot.data?['local'] ?? [];

            if (serverMissions.isEmpty && localMissions.isEmpty) {
              return const Center(child: Text('Keine Missionen gefunden.'));
            }

            return ListView(
              padding: const EdgeInsets.all(8.0),
              children: [
                if (serverMissions.isNotEmpty)
                  _buildMissionList(
                    context,
                    title: 'Server Missionen',
                    missionFiles: serverMissions,
                    isLocal: false,
                  ),
                if (localMissions.isNotEmpty)
                  _buildMissionList(
                    context,
                    title: 'Auf diesem Gerät',
                    missionFiles: localMissions,
                    isLocal: true,
                  ),
              ],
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

  Widget _buildMissionList(BuildContext context, {
    required String title,
    required List<dynamic> missionFiles,
    required bool isLocal,
  }) {
    return ExpansionTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      initiallyExpanded: true,
      children: List.generate(missionFiles.length, (index) {
        final missionFileName = missionFiles[index] as String;
        final missionDisplayName = missionFileName.replaceAll('.cluemaster', '').trim();

        return Card(
          clipBehavior: Clip.antiAlias,
          margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(51),
              child: Icon(isLocal ? Icons.phone_android : Icons.cloud_outlined, color: Theme.of(context).colorScheme.primary),
            ),
            title: Text(missionDisplayName, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: const Icon(Icons.chevron_right, color: Colors.white54),
            onTap: () => _selectAndStartHunt(missionFileName, isLocal: isLocal),
          ),
        );
      }),
    );
  }
}

