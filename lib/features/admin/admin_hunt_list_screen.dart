// lib/features/admin/admin_hunt_list_screen.dart

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/import_export_service.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import 'admin_dashboard_screen.dart';
import 'admin_change_password_screen.dart';
import 'admin_mission_control_screen.dart';

import 'package:clue_master/features/dashboard/dashboard_screen.dart';

import '../../core/services/ai_prompt_library.dart'; // Added this line
import 'admin_ai_generator_screen.dart';
import 'state/hunt_provider.dart';

class AdminHuntListScreen extends StatefulWidget {
  const AdminHuntListScreen({super.key});

  @override
  State<AdminHuntListScreen> createState() => _AdminHuntListScreenState();
}

class _AdminHuntListScreenState extends State<AdminHuntListScreen> {
  final _huntRepository = HuntRepository();
  final _importExportService = ImportExportService();
  List<Hunt> _hunts = [];
  bool _isNavigating = false;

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

  // HILFSMETHODE für sichere Navigation
  Future<void> _safeNavigate(Future<void> Function() navAction) async {
    if (_isNavigating) return;
    if (mounted) {
      setState(() => _isNavigating = true);
    }
    await navAction();
    if (mounted) {
      setState(() => _isNavigating = false);
    }
  }

    Future<void> _navigateToNewHunt() async {
    _safeNavigate(() async {
      print('[_navigateToNewHunt] - Start');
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
                TextButton(
                  onPressed: () {
                    print('[_navigateToNewHunt] - Dialog: Abbrechen pressed');
                    Navigator.pop(context);
                  },
                  child: const Text('Abbrechen'),
                ),
                TextButton(
                  onPressed: () {
                    final numberOfStations = int.tryParse(numberOfStationsController.text);
                    if (nameController.text.isNotEmpty &&
                        selectedArchetype != null &&
                        selectedAgeGroup != null &&
                        numberOfStations != null &&
                        numberOfStations > 0) {
                      print('[_navigateToNewHunt] - Dialog: Erstellen pressed with name: ${nameController.text}, archetype: $selectedArchetype, ageGroup: $selectedAgeGroup, stations: $numberOfStations, modifiers: $selectedModifiers');
                      Navigator.pop(context, {
                        'name': nameController.text,
                        'archetype': selectedArchetype,
                        'ageGroup': selectedAgeGroup,
                        'numberOfStations': numberOfStations,
                        'selectedModifiers': selectedModifiers,
                      });
                    } else {
                      print('[_navigateToNewHunt] - Dialog: Erstellen pressed with missing/invalid info');
                    }
                  },
                  child: const Text('Erstellen'),
                ),
              ],
            );
          },
        ),
      );

      print('[_navigateToNewHunt] - result: $result');

      if (result != null && result['name'] != null && result['archetype'] != null && result['ageGroup'] != null && result['numberOfStations'] != null && result['selectedModifiers'] != null) {
        final newHuntProvider = HuntProvider();
        print('[_navigateToNewHunt] - Calling createNewHunt on new provider');
        final newHunt = await newHuntProvider.createNewHunt(
          result['name']!,
          archetype: result['archetype']!,
          ageGroup: result['ageGroup']!,
          numberOfStations: result['numberOfStations']!,
          selectedModifiers: List<String>.from(result['selectedModifiers']!),
        );
        newHuntProvider.loadHunt(newHunt);
        print('[_navigateToNewHunt] - createNewHunt returned: ${newHunt.name}');
        if (mounted) {
          print('[_navigateToNewHunt] - Navigating to Dashboard with new provider');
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
      } else {
        print('[_navigateToNewHunt] - User cancelled or missing/invalid info');
      }
      print('[_navigateToNewHunt] - End');
    });
  }

  // Removed _navigateToDashboard as it's now inlined for new hunt creation
  // void _navigateToDashboard(Hunt hunt) {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (_) => AdminDashboardScreen(hunt: hunt),
  //     ),
  //   ).then((_) => _loadHunts());
  // }

  void _navigateToDashboard(Hunt hunt) {
    _safeNavigate(() async {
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

  // Removed _navigateToDashboard as it's now inlined for new hunt creation
  // void _navigateToDashboard(Hunt hunt) {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (_) => AdminDashboardScreen(hunt: hunt),
  //     ),
  //   ).then((_) => _loadHunts());
  // }

  void _navigateToDashboard(Hunt hunt) {
    _safeNavigate(() async {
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
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop || _isNavigating) return;
        Navigator.of(context).maybePop(true);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const AutoSizeText(
            'Mission Room',
            maxLines: 1,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.dashboard),
              tooltip: 'Dashboard',
              onPressed: () {
                _safeNavigate(() async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DashboardScreen()),
                  );
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.lock_outline),
              tooltip: 'Passwort ändern',
              onPressed: () {
                _safeNavigate(() async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminChangePasswordScreen()),
                  );
                });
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
                                        icon: const Icon(Icons.alt_route_outlined),
                                        tooltip: 'Kapitelübersicht',
                                        onPressed: () => _navigateToMissionControl(hunt),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        tooltip: 'Mission bearbeiten',
                                        onPressed: () => _navigateToDashboard(hunt),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.share, color: Colors.blue),
                                        tooltip: 'Mission teilen/exportieren',
                                        onPressed: () => _exportHuntWithFeedback(hunt),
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
              _safeNavigate(() => _navigateToNewHunt());
            } else if (value == 'import') {
              _importHunt(); // This already has its own internal logic, no need to wrap here
            } else if (value == 'ai') {
              _safeNavigate(() => _navigateToAiGenerator());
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
          child: const FloatingActionButton.extended(
            onPressed: null,
            label: Text('Hinzufügen'),
            icon: Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}