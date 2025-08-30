import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/import_export_service.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import 'admin_dashboard_screen.dart';
import 'admin_change_password_screen.dart';
import 'admin_mission_control_screen.dart';
import 'admin_hunt_settings_screen.dart'; // NEW
import 'admin_editor_screen.dart'; // NEW: For Station Editor

import 'package:clue_master/features/dashboard/dashboard_screen.dart';

import '../../core/services/ai_prompt_library.dart'; // Added this line
import 'admin_ai_generator_screen.dart';
import 'package:clue_master/features/shared/widgets/app_button.dart';
import 'state/hunt_provider.dart';
import '../../main.dart'; // Added

class AdminHuntListScreen extends StatefulWidget {
  const AdminHuntListScreen({super.key});

  @override
  State<AdminHuntListScreen> createState() => _AdminHuntListScreenState();
}

class _AdminHuntListScreenState extends State<AdminHuntListScreen> with RouteAware {
  final _huntRepository = HuntRepository();
  final _importExportService = ImportExportService();
  List<Hunt> _hunts = [];
  bool _isNavigating = false;
  bool _routeSubscribed = false;

  @override
  void initState() {
    super.initState();
    _loadHunts(); // ok in initState
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (!_routeSubscribed && route is PageRoute) {
      routeObserver.subscribe(this, route); // sicher hier
      _routeSubscribed = true;
    }
  }

  @override
  void dispose() {
    if (_routeSubscribed) {
      routeObserver.unsubscribe(this);
    }
    super.dispose();
  }

  @override
  void didPopNext() {
    _isNavigating = false; // Reset navigation flag
    _loadHunts();
  }

  Future<void> _loadHunts() async {
    final loadedHunts = await _huntRepository.loadHunts();
    if (mounted) {
      setState(() => _hunts = loadedHunts);
    }
  }

  // HILFSMETHODE für sichere Navigation
  Future<void> _safeNavigate(Future<void> Function() navAction) async {
    if (_isNavigating) return;
    if (!mounted) return; // New check at the very beginning

    setState(() => _isNavigating = true);
    try {
      await navAction();
    } finally {
      if (mounted) { // Ensure setState is only called if mounted
        setState(() => _isNavigating = false);
      }
    }
  }

    Future<void> _navigateToNewHunt() async {
    _safeNavigate(() async {
      final nameController = TextEditingController();
      final numberOfStationsController = TextEditingController(text: '6'); // Default to 6 stations
      final archetypes = AiPromptLibrary.archetypePrompts.keys.toList();
      final ageGroups = AiPromptLibrary.ageGroupPrompts.keys.toList();
      final availableModifiers = AiPromptLibrary.languageModifiers.keys.toList(); // New: Get available modifiers
      String? selectedArchetype = archetypes.isNotEmpty ? archetypes.first : null;
      String? selectedAgeGroup = ageGroups.isNotEmpty ? ageGroups.first : null;
      List<String> selectedModifiers = []; // New: To store selected modifiers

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
                    }).toList(),
                  ],
                ),
              ),
              actions: [
                AppButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Abbrechen'),
                  variant: AppButtonVariant.tertiary,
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
          selectedModifiers: List<String>.from(result['selectedModifiers']!),
          existingCodes: _hunts.expand((hunt) => hunt.clues.keys).toList(), // Pass existing codes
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
          _loadHunts();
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
      _loadHunts();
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

  // NEW: Navigate to AdminEditorScreen
  void _navigateToStationEditor(Hunt hunt) {
    _safeNavigate(() async {
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: HuntProvider()..loadHunt(hunt),
            child: AdminEditorScreen(hunt: hunt), // Pass the hunt to the editor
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
                    child: const Text('Abbrechen'),
                    variant: AppButtonVariant.tertiary,
                ),
                AppButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Löschen'),
                    variant: AppButtonVariant.danger,
                ),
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
      _loadHunts();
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
        _loadHunts();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const AutoSizeText(
          'Mission Room',
          maxLines: 1,
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            tooltip: 'Admin-Bereich verlassen',
            icon: const Icon(Icons.exit_to_app),
          ),
          IconButton(
            onPressed: () {
              _safeNavigate(() async {
                if (!mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DashboardScreen()),
                );
              });
            },
            tooltip: 'Dashboard',
            icon: const Icon(Icons.dashboard),
          ),
          IconButton(
            onPressed: () {
              _safeNavigate(() async {
                if (!mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AdminChangePasswordScreen()),
                );
              });
            },
            tooltip: 'Passwort ändern',
            icon: const Icon(Icons.lock_outline),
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
                        child: Column(
                          children: [
                            ListTile(
                              title: Text(hunt.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${hunt.clues.length} Stationen'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                _navigateToDashboard(hunt);
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end, // Align buttons to the right
                                children: [
                                  IconButton(
                                    onPressed: () => _navigateToMissionControl(hunt),
                                    tooltip: 'Kapitelübersicht',
                                    icon: const Icon(Icons.alt_route_outlined),
                                    iconSize: 20, // Smaller icon size
                                    visualDensity: VisualDensity.compact, // Make it more compact
                                  ),
                                  // REMOVED IconButton with Icons.settings
                                  IconButton(
                                    onPressed: () => _exportHuntWithFeedback(hunt),
                                    tooltip: 'Mission teilen/exportieren',
                                    icon: const Icon(Icons.share, color: Colors.blue),
                                    iconSize: 20, // Smaller icon size
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  IconButton(
                                    onPressed: () => _deleteHunt(hunt),
                                    tooltip: 'Mission löschen',
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    iconSize: 20, // Smaller icon size
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ),
                          ],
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
            _navigateToNewHunt();         // <— kein _safeNavigate hier!
          } else if (value == 'import') {
            _importHunt();
          } else if (value == 'ai') {
            _navigateToAiGenerator();     // dito
          }
        },
        child: AppButton(
          onPressed: null, // This button is just a placeholder for the PopupMenuButton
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
}

import 'admin_editor_screen.dart'; // NEW: For Station Editor

import 'package:clue_master/features/dashboard/dashboard_screen.dart';

import '../../core/services/ai_prompt_library.dart'; // Added this line
import 'admin_ai_generator_screen.dart';
import 'package:clue_master/features/shared/widgets/app_button.dart';
import 'state/hunt_provider.dart';
import '../../main.dart'; // Added



class AdminHuntListScreen extends StatefulWidget {
  const AdminHuntListScreen({super.key});

  @override
  State<AdminHuntListScreen> createState() => _AdminHuntListScreenState();
}

class _AdminHuntListScreenState extends State<AdminHuntListScreen> with RouteAware {
  final _huntRepository = HuntRepository();
  final _importExportService = ImportExportService();
  List<Hunt> _hunts = [];
  bool _isNavigating = false;
  bool _routeSubscribed = false;

  @override
  void initState() {
    super.initState();
    _loadHunts(); // ok in initState
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (!_routeSubscribed && route is PageRoute) {
      routeObserver.subscribe(this, route); // sicher hier
      _routeSubscribed = true;
    }
  }

  @override
  void dispose() {
    if (_routeSubscribed) {
      routeObserver.unsubscribe(this);
    }
    super.dispose();
  }

  @override
  void didPopNext() {
    _isNavigating = false; // Reset navigation flag
    _loadHunts();
  }

  Future<void> _loadHunts() async {
    final loadedHunts = await _huntRepository.loadHunts();
    if (mounted) {
      setState(() => _hunts = loadedHunts);
    }
  }

  // HILFSMETHODE für sichere Navigation
  Future<void> _safeNavigate(Future<void> Function() navAction) async {
    if (_isNavigating) return;
    if (!mounted) return; // New check at the very beginning

    setState(() => _isNavigating = true);
    try {
      await navAction();
    } finally {
      if (mounted) { // Ensure setState is only called if mounted
        setState(() => _isNavigating = false);
      }
    }
  }

    Future<void> _navigateToNewHunt() async {
    _safeNavigate(() async {
      final nameController = TextEditingController();
      final numberOfStationsController = TextEditingController(text: '6'); // Default to 6 stations
      final archetypes = AiPromptLibrary.archetypePrompts.keys.toList();
      final ageGroups = AiPromptLibrary.ageGroupPrompts.keys.toList();
      final availableModifiers = AiPromptLibrary.languageModifiers.keys.toList(); // New: Get available modifiers
      String? selectedArchetype = archetypes.isNotEmpty ? archetypes.first : null;
      String? selectedAgeGroup = ageGroups.isNotEmpty ? ageGroups.first : null;
      List<String> selectedModifiers = []; // New: To store selected modifiers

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
                    }).toList(),
                  ],
                ),
              ),
              actions: [
                AppButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Abbrechen'),
                  variant: AppButtonVariant.tertiary,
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
          selectedModifiers: List<String>.from(result['selectedModifiers']!),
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
          _loadHunts();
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
      _loadHunts();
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
                    child: const Text('Abbrechen'),
                    variant: AppButtonVariant.tertiary,
                ),
                AppButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Löschen'),
                    variant: AppButtonVariant.danger,
                ),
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
      _loadHunts();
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
        _loadHunts();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const AutoSizeText(
          'Mission Room',
          maxLines: 1,
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            tooltip: 'Admin-Bereich verlassen',
            icon: const Icon(Icons.exit_to_app),
          ),
          IconButton(
            onPressed: () {
              _safeNavigate(() async {
                if (!mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DashboardScreen()),
                );
              });
            },
            tooltip: 'Dashboard',
            icon: const Icon(Icons.dashboard),
          ),
          IconButton(
            onPressed: () {
              _safeNavigate(() async {
                if (!mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AdminChangePasswordScreen()),
                );
              });
            },
            tooltip: 'Passwort ändern',
            icon: const Icon(Icons.lock_outline),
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
                        child: Column(
                          children: [
                            ListTile(
                              title: Text(hunt.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${hunt.clues.length} Stationen'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                _navigateToDashboard(hunt);
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end, // Align buttons to the right
                                children: [
                                  IconButton(
                                    onPressed: () => _navigateToMissionControl(hunt),
                                    tooltip: 'Kapitelübersicht',
                                    icon: const Icon(Icons.alt_route_outlined),
                                    iconSize: 20, // Smaller icon size
                                    visualDensity: VisualDensity.compact, // Make it more compact
                                  ),
                                  // REMOVED IconButton with Icons.settings
                                  IconButton(
                                    onPressed: () => _exportHuntWithFeedback(hunt),
                                    tooltip: 'Mission teilen/exportieren',
                                    icon: const Icon(Icons.share, color: Colors.blue),
                                    iconSize: 20, // Smaller icon size
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  IconButton(
                                    onPressed: () => _deleteHunt(hunt),
                                    tooltip: 'Mission löschen',
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    iconSize: 20, // Smaller icon size
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ),
                          ],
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
            _navigateToNewHunt();         // <— kein _safeNavigate hier!
          } else if (value == 'import') {
            _importHunt();
          } else if (value == 'ai') {
            _navigateToAiGenerator();     // dito
          }
        },
        child: AppButton(
          onPressed: null, // This button is just a placeholder for the PopupMenuButton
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
}