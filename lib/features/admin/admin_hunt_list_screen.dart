// lib/features/admin/admin_hunt_list_screen.dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive_io.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:clue_master/data/models/server_mission_info.dart';
import 'package:clue_master/features/admin/admin_ai_generator_screen.dart';
import 'package:clue_master/features/admin/admin_mission_control_screen.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'package:clue_master/features/dashboard/dashboard_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../../core/services/ai_prompt_library.dart';
import '../../core/services/api_service.dart';
import '../../core/services/import_export_service.dart';
import '../../core/theme/theme_provider.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import '../../main.dart';
import '../../utils/uri_path_helper.dart';
import 'admin_change_password_screen.dart';
import 'admin_dashboard_screen.dart';
import 'package:clue_master/features/shared/widgets/app_button.dart';

class AdminHuntListScreen extends StatefulWidget {
  final Hunt? huntToAutoOpen;

  const AdminHuntListScreen({super.key, this.huntToAutoOpen});

  @override
  State<AdminHuntListScreen> createState() => _AdminHuntListScreenState();
}

class _AdminHuntListScreenState extends State<AdminHuntListScreen>
    with SingleTickerProviderStateMixin, RouteAware {
  late TabController _tabController;

  // Repositories and Services
  final _huntRepository = HuntRepository();
  final _importExportService = ImportExportService();
  final _apiService = ApiService();

  // State for Local Tab
  List<Hunt> _localHunts = [];

  // State for Server Tab
  Future<List<ServerMissionInfo>>? _serverMissionsFuture;
  List<Hunt> _localWorkingCopies = [];

  // General State
  bool _isNavigating = false;
  bool _routeSubscribed = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAllData();

    if (widget.huntToAutoOpen != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _navigateToDashboard(widget.huntToAutoOpen!);
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (!_routeSubscribed && route is PageRoute) {
      routeObserver.subscribe(this, route);
      _routeSubscribed = true;
    }
  }

  @override
  void dispose() {
    if (_routeSubscribed) {
      routeObserver.unsubscribe(this);
    }
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didPopNext() {
    _isNavigating = false;
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;
    // Load data for both tabs simultaneously
    setState(() {
      // Server Tab
      _serverMissionsFuture = _apiService.getMissionStatusList();
      // Local Tab
      _loadLocalHunts();
      _loadLocalWorkingCopies();
    });
  }

  Future<void> _loadLocalHunts() async {
    final loadedHunts = await _huntRepository.loadHunts();
    if (mounted) {
      setState(() => _localHunts = loadedHunts);
    }
  }
  
  Future<void> _loadLocalWorkingCopies() async {
    final copies = await _huntRepository.loadWorkingCopies();
    if (mounted) {
      setState(() {
        _localWorkingCopies = copies;
      });
    }
  }

  Future<void> _safeNavigate(Future<void> Function() navAction) async {
    if (_isNavigating) return;
    if (!mounted) return;

    setState(() => _isNavigating = true);
    try {
      await navAction();
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
      }
    }
  }

  // --- LOCAL TAB LOGIC ---
  
  Future<void> _navigateToNewHunt() async {
    _safeNavigate(() async {
      final nameController = TextEditingController();
      final numberOfStationsController = TextEditingController(text: '6');
      final archetypes = AiPromptLibrary.archetypePrompts.keys.toList();
      final ageGroups = AiPromptLibrary.ageGroupPrompts.keys.toList();
      final availableModifiers = AiPromptLibrary.languageModifiers.keys.toList();
      String? selectedArchetype = archetypes.isNotEmpty ? archetypes.first : null;
      String? selectedAgeGroup = ageGroups.isNotEmpty ? ageGroups.first : null;
      List<String> selectedModifiers = [];

      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Neue Mission erstellen'),
              insetPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(hintText: 'Name der Mission'),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Wähle einen Archetyp',
                        border: OutlineInputBorder(),
                      ),
                      value: selectedArchetype,
                      items: archetypes.map((String archetype) {
                        return DropdownMenuItem<String>(
                          value: archetype,
                          child: Text(archetype),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setDialogState(() {
                          selectedArchetype = newValue;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Wähle eine Altersgruppe',
                        border: OutlineInputBorder(),
                      ),
                      value: selectedAgeGroup,
                      items: ageGroups.map((String ageGroup) {
                        return DropdownMenuItem<String>(
                          value: ageGroup,
                          child: Text(ageGroup),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setDialogState(() {
                          selectedAgeGroup = newValue;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: numberOfStationsController,
                      decoration: const InputDecoration(
                        labelText: 'Anzahl der Stationen',
                        hintText: 'z.B. 6',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    const Text('Zusätzliche Modifikatoren:', style: TextStyle(fontWeight: FontWeight.bold)),
                    ...availableModifiers.map((modifier) {
                      return CheckboxListTile(
                        title: Text(modifier),
                        value: selectedModifiers.contains(modifier),
                        onChanged: (bool? value) {
                          setDialogState(() {
                            if (value == true) {
                              selectedModifiers.add(modifier);
                            } else {
                              selectedModifiers.remove(modifier);
                            }
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                AppButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  variant: AppButtonVariant.tertiary,
                  child: const Text('Abbrechen'),
                ),
                AppButton(
                  onPressed: () {
                    final numberOfStations = int.tryParse(numberOfStationsController.text);
                    if (nameController.text.isNotEmpty &&
                        selectedArchetype != null &&
                        selectedAgeGroup != null &&
                        numberOfStations != null &&
                        numberOfStations > 0) {
                      Navigator.pop(context, {
                        'name': nameController.text,
                        'archetype': selectedArchetype,
                        'ageGroup': selectedAgeGroup,
                        'numberOfStations': numberOfStations,
                        'selectedModifiers': selectedModifiers,
                      });
                    }
                  },
                  child: const Text('Erstellen'),
                ),
              ],
            );
          },
        ),
      );

      if (result != null && result['name'] != null && result['archetype'] != null && result['ageGroup'] != null && result['numberOfStations'] != null && result['selectedModifiers'] != null) {
        final newHuntProvider = HuntProvider();
        final newHunt = await newHuntProvider.createNewHunt(
          result['name']!,
          archetype: result['archetype']!,
          ageGroup: result['ageGroup']!,
          numberOfStations: result['numberOfStations']!,
          selectedModifiers: List<String>.from(result['selectedModifiers']),
          existingCodes: _localHunts.expand((hunt) => hunt.clues.keys).toList(),
        );
        newHuntProvider.loadHunt(newHunt);
        if (mounted) {
          if (!mounted) return;
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: newHuntProvider,
                child: AdminDashboardScreen(hunt: newHunt),
              ),
            ),
          );
          _loadAllData();
        }
      }
    });
  }

  void _navigateToDashboard(Hunt hunt) {
    _safeNavigate(() async {
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdminDashboardScreen(hunt: hunt),
        ),
      );
      _loadAllData();
    });
  }

  void _navigateToMissionControl(Hunt hunt) {
    _safeNavigate(() async {
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: HuntProvider()..loadHunt(hunt),
            child: const AdminMissionControlScreen(),
          ),
        ),
      );
    });
  }

  Future<void> _deleteHunt(Hunt huntToDelete) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text('Mission löschen?'),
              content: Text(
                  'Möchtest du die Mission "${huntToDelete.name}" wirklich endgültig löschen?'),
              actions: [
                AppButton(
                    onPressed: () => Navigator.pop(context, false),
                    variant: AppButtonVariant.tertiary,
                    child: const Text('Abbrechen'),
                ),
                AppButton(
                    onPressed: () => Navigator.pop(context, true),
                    variant: AppButtonVariant.danger,
                    child: const Text('Löschen'),
                ),
              ],
            ));

    if (confirm == true) {
      _localHunts.removeWhere((hunt) => hunt.name == huntToDelete.name);
      await _huntRepository.saveHunts(_localHunts);
      _loadAllData();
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
      _loadAllData();
    }
  }

  Future<void> _navigateToAiGenerator() async {
    _safeNavigate(() async {
      if (!mounted) return;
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
        _loadAllData();
      }
    });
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

  // --- SERVER TAB LOGIC ---
  Future<void> _handleLockedMissionTap(ServerMissionInfo missionInfo) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mission gesperrt'),
        content: Text(
            'Diese Mission wird gerade von "${missionInfo.lockedBy}" bearbeitet.\n\nMöchtest du die Sperre aufheben? Dies kann zu Konflikten führen, wenn die andere Person noch arbeitet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sperre aufheben'),
            style: TextButton.styleFrom(foregroundColor: Colors.orangeAccent),
          ),
        ],
      ),
    );

    if (confirm == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Entsperre "${missionInfo.fileName}"...')),
      );
      final success = await _apiService.forceUnlockMission(missionInfo.fileName);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Mission entsperrt!'), backgroundColor: Colors.green),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Entsperren fehlgeschlagen.'), backgroundColor: Colors.red),
          );
        }
        _loadAllData(); // Refresh the list
      }
    }
  }

  Future<void> _checkoutAndEditMission(ServerMissionInfo missionInfo) async {
    if (_isNavigating) return;
    setState(() => _isNavigating = true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${missionInfo.fileName}" wird ausgecheckt...')),
    );

    try {
      final Uint8List zipData = await _apiService.checkoutMission(missionInfo.fileName);
      final archive = ZipDecoder().decodeBytes(zipData);
      final huntJsonFile = archive.findFile('hunt.json');
      if (huntJsonFile == null) throw Exception("hunt.json nicht im Archiv gefunden.");
      
      final huntJsonString = utf8.decode(huntJsonFile.content as List<int>);
      final huntData = jsonDecode(huntJsonString);
      final originalNameFromJson = huntData['name'];

      final cleanInternalId = Uri.decodeComponent(missionInfo.fileName.replaceAll('.cluemaster', ''));
      huntData['name'] = cleanInternalId;
      
      if (huntData['displayName'] == null || (huntData['displayName'] as String).trim().isEmpty) {
        huntData['displayName'] = originalNameFromJson;
      }
      
      final appDir = await getApplicationDocumentsDirectory();
      final workingDir = Directory(path.join(appDir.path, 'working_copies', cleanInternalId));
      
      if (await workingDir.exists()) {
        await workingDir.delete(recursive: true);
      }
      await workingDir.create(recursive: true);

      for (var file in archive.files) {
        if (file.name.startsWith('media/')) {
          final mediaFile = File(path.join(workingDir.path, file.name));
          await mediaFile.create(recursive: true);
          await mediaFile.writeAsBytes(file.content as List<int>);
        }
      }

      String? convertToLocalPath(String? mediaPath) {
        if (mediaPath != null && mediaPath.startsWith('media/')) {
          return Uri.file(path.join(workingDir.path, mediaPath)).toString();
        }
        return mediaPath;
      }
      
      huntData['briefingImageUrl'] = convertToLocalPath(huntData['briefingImageUrl']);
      (huntData['clues'] as Map<String, dynamic>).forEach((code, clueJson) {
         clueJson['content'] = convertToLocalPath(clueJson['content']);
         clueJson['backgroundImagePath'] = convertToLocalPath(clueJson['backgroundImagePath']);
      });

      final workingCopyHunt = Hunt.fromJson(huntData);
      await _huntRepository.saveWorkingCopy(workingCopyHunt);

      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AdminDashboardScreen(hunt: workingCopyHunt)),
        );
      }

    } catch (e) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fehler beim Auschecken: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
        _loadAllData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const AutoSizeText('Admin-Zentrale', maxLines: 1),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminChangePasswordScreen()));
            },
            tooltip: 'Passwort ändern',
            icon: const Icon(Icons.lock_outline),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            tooltip: 'Admin-Bereich verlassen',
            icon: const Icon(Icons.exit_to_app),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.dns), text: 'Server'),
            Tab(icon: Icon(Icons.phone_android), text: 'Lokal'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildServerMissionsTab(),
          _buildLocalMissionsTab(),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildFloatingActionButton() {
    return AnimatedBuilder(
      animation: _tabController.animation!,
      builder: (context, child) {
        // Show FAB only on local tab (index 1)
        final showFab = _tabController.index == 1;
        return showFab ? child! : const SizedBox.shrink();
      },
      child: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'new') {
            _navigateToNewHunt();
          } else if (value == 'import') {
            _importHunt();
          } else if (value == 'ai') {
            _navigateToAiGenerator();
          }
        },
        child: AppButton(
          onPressed: null,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add),
              SizedBox(width: 8),
              Text('Hinzufügen'),
            ],
          ),
        ),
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
      ),
    );
  }

  Widget _buildServerMissionsTab() {
    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: FutureBuilder<List<ServerMissionInfo>>(
        future: _serverMissionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Fehler: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Keine Missionen auf dem Server gefunden."));
          }

          final serverMissions = snapshot.data!;
          
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80, top: 8),
            itemCount: serverMissions.length,
            itemBuilder: (context, index) {
              final missionInfo = serverMissions[index];
              final localName = missionInfo.fileName.replaceAll('.cluemaster', '');
              final isBeingEditedLocally = _localWorkingCopies.any((h) => h.name == localName);

              IconData statusIcon;
              Color statusColor;
              String statusText;
              VoidCallback onTap;

              if (isBeingEditedLocally) {
                statusIcon = Icons.edit_note;
                statusColor = Colors.orangeAccent;
                statusText = 'Wird von DIR bearbeitet';
                final localCopy = _localWorkingCopies.firstWhere((h) => h.name == localName);
                onTap = () {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => AdminDashboardScreen(hunt: localCopy)));
                };
              } else if (missionInfo.isLocked) {
                statusIcon = Icons.lock;
                statusColor = Colors.redAccent;
                statusText = 'Gesperrt von: ${missionInfo.lockedBy ?? 'Unbekannt'}';
                onTap = () => _handleLockedMissionTap(missionInfo);
              } else {
                statusIcon = Icons.lock_open;
                statusColor = Colors.greenAccent;
                statusText = 'Bereit zum Bearbeiten';
                onTap = () => _checkoutAndEditMission(missionInfo);
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: ListTile(
                  leading: Icon(statusIcon, color: statusColor),
                  title: Text(localName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(statusText),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onTap,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLocalMissionsTab() {
    return _localHunts.isEmpty
        ? const Center(
            child: Text('Keine lokalen Missionen gefunden.'),
          )
        : ListView.builder(
            padding: const EdgeInsets.only(bottom: 80, top: 8),
            itemCount: _localHunts.length,
            itemBuilder: (context, index) {
              final hunt = _localHunts[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Column(
                  children: [
                    ListTile(
                      title: Text(hunt.displayName ?? hunt.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${hunt.clues.length} Stationen'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _navigateToDashboard(hunt),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: () => _navigateToMissionControl(hunt),
                            tooltip: 'Kapitelübersicht',
                            icon: const Icon(Icons.alt_route_outlined),
                            iconSize: 20,
                            visualDensity: VisualDensity.compact,
                          ),
                          IconButton(
                            onPressed: () => _exportHuntWithFeedback(hunt),
                            tooltip: 'Mission teilen/exportieren',
                            icon: const Icon(Icons.share, color: Colors.blue),
                            iconSize: 20,
                            visualDensity: VisualDensity.compact,
                          ),
                          IconButton(
                            onPressed: () => _deleteHunt(hunt),
                            tooltip: 'Mission löschen',
                            icon: const Icon(Icons.delete, color: Colors.red),
                            iconSize: 20,
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
  }
}

