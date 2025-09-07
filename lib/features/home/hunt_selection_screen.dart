// lib/features/home/hunt_selection_screen.dart

// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data'; // Wichtig für die Verarbeitung von Bytes
import 'package:archive/archive.dart'; // Wichtig für ZIP-Dateien
import 'package:auto_size_text/auto_size_text.dart';
import 'package:clue_master/core/theme/app_theme.dart';
import 'package:clue_master/core/theme/theme_provider.dart';
import 'package:clue_master/data/models/hunt_progress.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../admin/state/desktop_editor_provider.dart';
import '../admin/desktop_editor_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;

import '../../core/services/import_export_service.dart';
import '../../core/services/api_service.dart';
import '../../data/models/hunt.dart';
import 'home_screen.dart';
import '../admin/admin_login_screen.dart';
import 'briefing_screen.dart';
import '../clue/statistics_screen.dart';
import '../shared/about_screen.dart';
import 'package:clue_master/features/shared/widgets/app_button.dart';
import 'package:clue_master/data/repositories/hunt_repository.dart';

class HuntSelectionScreen extends StatefulWidget {
  const HuntSelectionScreen({super.key});

  @override
  State<HuntSelectionScreen> createState() => _HuntSelectionScreenState();
}

class _HuntSelectionScreenState extends State<HuntSelectionScreen> {
  final _importExportService = ImportExportService();
  final _apiService = ApiService();
  final _huntRepository = HuntRepository();

  List<dynamic>? _serverMissions;
  List<Hunt>? _localMissions;
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllMissions();
  }

  Future<void> _loadAllMissions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _serverMissions = null;
      _localMissions = null;
    });

    try {
      final serverMissions = await _apiService.getMissionList();
      if (mounted) {
        setState(() {
          _serverMissions = serverMissions;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Server nicht erreichbar: ${e.toString()}";
        });
      }
    }

    try {
      final localMissions = await _huntRepository.loadHunts();
      if (mounted) {
        setState(() {
          _localMissions = localMissions;
        });
      }
    } catch (e) {
      // Fehler beim Laden lokaler Missionen ist weniger kritisch
      debugPrint("Fehler beim Laden lokaler Missionen: $e");
    }

    setState(() {
      _isLoading = false;
    });
  }

  // --- START: ANGEPASSTE LOGIK ZUM STARTEN EINER SERVER-MISSION ---
  Future<void> _selectAndStartServerHunt(String missionFileName) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // 1. Lade die rohen ZIP-Daten vom Server
      final Uint8List zipBytes = await _apiService.getMissionDetailsAsBytes(missionFileName);
      
      // 2. Entpacke das Archiv im Speicher
      final archive = ZipDecoder().decodeBytes(zipBytes);

      // 3. Finde die hunt.json und dekodiere sie
      final huntJsonFile = archive.findFile('hunt.json');
      if (huntJsonFile == null) {
        throw Exception("Die Missionsdatei ist beschädigt (hunt.json fehlt).");
      }
      final huntJsonString = utf8.decode(huntJsonFile.content as List<int>);
      final Map<String, dynamic> huntData = jsonDecode(huntJsonString);

      // 4. Erstelle ein temporäres Verzeichnis für diese Mission
      final tempDir = await getTemporaryDirectory();
      final missionTempDir = Directory(p.join(tempDir.path, missionFileName));
      if (await missionTempDir.exists()) {
        await missionTempDir.delete(recursive: true);
      }
      await missionTempDir.create(recursive: true);

      // 5. Entpacke alle Mediendateien und schreibe Pfade um
      for (var file in archive.files) {
        if (file.isFile && file.name.startsWith('media/')) {
          final mediaFile = File(p.join(missionTempDir.path, file.name));
          await mediaFile.create(recursive: true);
          await mediaFile.writeAsBytes(file.content as List<int>);
        }
      }

      // Helferfunktion, um Pfade umzuschreiben
      String? convertToLocalPath(String? mediaPath) {
        if (mediaPath != null && mediaPath.startsWith('media/')) {
          return Uri.file(p.join(missionTempDir.path, mediaPath)).toString();
        }
        return mediaPath;
      }

      huntData['briefingImageUrl'] = convertToLocalPath(huntData['briefingImageUrl']);

      (huntData['clues'] as Map<String, dynamic>).forEach((code, clueJson) {
        clueJson['content'] = convertToLocalPath(clueJson['content']);
        clueJson['backgroundImagePath'] = convertToLocalPath(clueJson['backgroundImagePath']);
        
        if (clueJson['itemInteractions'] != null) {
          for (var interactionJson in (clueJson['itemInteractions'] as List)) {
            if (interactionJson['successContentType'] == 'image') {
              interactionJson['successContent'] = convertToLocalPath(interactionJson['successContent']);
            }
          }
        }
      });
      
      // 6. Erstelle das Hunt-Objekt mit den korrigierten Pfaden
      final hunt = Hunt.fromJson(huntData);
      
      Navigator.pop(context); // Lade-Dialog schließen

      // 7. Erstelle einen neuen Spielstand und starte das Spiel
      final newProgress = HuntProgress(
        huntName: hunt.name,
        collectedItemIds: Set<String>.from(hunt.startingItemIds),
      );

      _navigateToGame(hunt, newProgress);

    } catch (e) {
      Navigator.pop(context); // Lade-Dialog schließen
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Laden der Server-Mission: $e'), backgroundColor: Colors.red),
      );
    }
  }
  // --- ENDE: ANGEPASSTE LOGIK ---
  
  void _selectAndStartLocalHunt(Hunt hunt) async {
    final newProgress = HuntProgress(
      huntName: hunt.name,
      collectedItemIds: Set<String>.from(hunt.startingItemIds),
    );
    _navigateToGame(hunt, newProgress);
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
      _loadAllMissions();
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
      _loadAllMissions();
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
       _loadAllMissions();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AutoSizeText(
          'MISSIONS-AUSWAHL',
          maxLines: 1,
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Liste neu laden',
            onPressed: _loadAllMissions,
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
          : RefreshIndicator(
              onRefresh: _loadAllMissions,
              child: ListView(
                padding: const EdgeInsets.all(8.0),
                children: [
                  if (_serverMissions != null && _serverMissions!.isNotEmpty)
                    _buildMissionSection(
                      context,
                      title: 'Verfügbare Server-Missionen',
                      missions: _serverMissions!,
                      isLocal: false,
                    ),
                  
                  if (_localMissions != null && _localMissions!.isNotEmpty)
                    _buildMissionSection(
                      context,
                      title: 'Lokale & Importierte Missionen',
                      missions: _localMissions!,
                      isLocal: true,
                    ),

                  if (_errorMessage != null)
                    _buildErrorState(context, _errorMessage!),
                    
                  if ((_serverMissions == null || _serverMissions!.isEmpty) && 
                      (_localMissions == null || _localMissions!.isEmpty) &&
                      _errorMessage == null)
                    _buildEmptyState(context),
                ],
              ),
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

  Widget _buildMissionSection(BuildContext context, {required String title, required List<dynamic> missions, required bool isLocal}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: missions.length,
          itemBuilder: (context, index) {
            final mission = missions[index];
            String displayName;
            VoidCallback onTap;

            if (isLocal) {
              final localHunt = mission as Hunt;
              displayName = localHunt.name;
              onTap = () => _selectAndStartLocalHunt(localHunt);
            } else {
              // Server-Missionen sind nur Dateinamen (Strings)
              final String missionFileName = mission as String;
              displayName = missionFileName.replaceAll('.cluemaster', '');
              onTap = () => _selectAndStartServerHunt(missionFileName);
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.symmetric(vertical: 6.0),
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(isLocal ? Icons.phone_android : Icons.dns),
                ),
                title: Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: const Icon(Icons.chevron_right),
                onTap: onTap,
              ),
            );
          },
        ),
        const Divider(height: 32),
      ],
    );
  }
  
  Widget _buildErrorState(BuildContext context, String error) {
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
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          'Keine Missionen verfügbar. Importiere eine .cluemaster Datei oder verbinde dich mit einem Server.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
