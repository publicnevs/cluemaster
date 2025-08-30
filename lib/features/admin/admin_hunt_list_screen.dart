import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/import_export_service.dart';
import '../../data/models/hunt.dart';
import 'admin_dashboard_screen.dart';
import 'admin_change_password_screen.dart';
import 'admin_mission_control_screen.dart';

import 'package:clue_master/features/dashboard/dashboard_screen.dart';

import '../../core/services/ai_prompt_library.dart';
import 'admin_ai_generator_screen.dart';
import 'package:clue_master/features/shared/widgets/app_button.dart';
import 'state/hunt_provider.dart';
import 'state/hunts_provider.dart';

class AdminHuntListScreen extends StatefulWidget {
  const AdminHuntListScreen({super.key});

  @override
  State<AdminHuntListScreen> createState() => _AdminHuntListScreenState();
}

class _AdminHuntListScreenState extends State<AdminHuntListScreen> {
  final _importExportService = ImportExportService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HuntsProvider>(context, listen: false).loadHunts();
    });
  }

  Future<void> _navigateToNewHunt() async {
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
                    decoration: const InputDecoration(labelText: 'Wähle einen Archetyp'),
                    value: selectedArchetype,
                    items: archetypes.map((String archetype) => DropdownMenuItem<String>(value: archetype, child: Text(archetype))).toList(),
                    onChanged: (String? newValue) => setDialogState(() => selectedArchetype = newValue),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Wähle eine Altersgruppe'),
                    value: selectedAgeGroup,
                    items: ageGroups.map((String ageGroup) => DropdownMenuItem<String>(value: ageGroup, child: Text(ageGroup))).toList(),
                    onChanged: (String? newValue) => setDialogState(() => selectedAgeGroup = newValue),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: numberOfStationsController,
                    decoration: const InputDecoration(labelText: 'Anzahl der Stationen', border: OutlineInputBorder()),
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
              AppButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen'), variant: AppButtonVariant.tertiary),
              AppButton(
                onPressed: () {
                  final numberOfStations = int.tryParse(numberOfStationsController.text);
                  if (nameController.text.isNotEmpty && selectedArchetype != null && selectedAgeGroup != null && numberOfStations != null && numberOfStations > 0) {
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

    if (result != null && mounted) {
      final tempHuntProvider = HuntProvider();
      final newHunt = await tempHuntProvider.createNewHunt(
        result['name']!,
        archetype: result['archetype']!,
        ageGroup: result['ageGroup']!,
        numberOfStations: result['numberOfStations']!,
        selectedModifiers: List<String>.from(result['selectedModifiers']!),
      );

      await Provider.of<HuntsProvider>(context, listen: false).reloadHunts();

      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) {
              final reloadedHunts = Provider.of<HuntsProvider>(context, listen: false).hunts;
              final huntForNav = reloadedHunts.firstWhere((h) => h.name == newHunt.name, orElse: () => newHunt);
              return AdminDashboardScreen(hunt: huntForNav);
            },
          ),
        );
      }
    }
  }

  void _navigateToDashboard(Hunt hunt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminDashboardScreen(hunt: hunt),
      ),
    );
  }

  void _navigateToMissionControl(Hunt hunt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: HuntProvider()..loadHunt(hunt),
          child: const AdminMissionControlScreen(),
        ),
      ),
    );
  }

  Future<void> _deleteHunt(Hunt huntToDelete) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text('Mission löschen?'),
              content: Text('Möchtest du die Mission "${huntToDelete.name}" wirklich endgültig löschen?'),
              actions: [
                AppButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen'), variant: AppButtonVariant.tertiary),
                AppButton(onPressed: () => Navigator.pop(context, true), child: const Text('Löschen'), variant: AppButtonVariant.danger),
              ],
            ));

    if (confirm == true && mounted) {
      await Provider.of<HuntsProvider>(context, listen: false).deleteHunt(huntToDelete);
    }
  }

  Future<void> _importHunt() async {
    final result = await _importExportService.importHunt();
    if (!mounted) return;

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Import abgebrochen.')));
    } else if (result == "ERROR") {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fehler: Die Datei konnte nicht importiert werden.'), backgroundColor: Colors.red));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Die Mission "$result" wurde erfolgreich importiert.'), backgroundColor: Colors.green));
      await Provider.of<HuntsProvider>(context, listen: false).reloadHunts();
    }
  }

  Future<void> _navigateToAiGenerator() async {
    final bool? missionCreated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AdminAiGeneratorScreen()),
    );
    if (missionCreated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Neue KI-Mission wurde zur Liste hinzugefügt!'), backgroundColor: Colors.green));
      await Provider.of<HuntsProvider>(context, listen: false).reloadHunts();
    }
  }

  Future<void> _exportHuntWithFeedback(Hunt hunt) async {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"${hunt.name}" wird zum Teilen vorbereitet...'), duration: const Duration(seconds: 4)));
    try {
      await _importExportService.exportHunt(hunt, context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fehler beim Exportieren: ${e.toString()}'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HuntsProvider>(
      builder: (context, huntsProvider, child) {
        final hunts = huntsProvider.hunts;
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const AutoSizeText('Mission Room', maxLines: 1),
            actions: [
              IconButton(onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst), tooltip: 'Admin-Bereich verlassen', icon: const Icon(Icons.exit_to_app)),
              IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DashboardScreen())), tooltip: 'Dashboard', icon: const Icon(Icons.dashboard)),
              IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminChangePasswordScreen())), tooltip: 'Passwort ändern', icon: const Icon(Icons.lock_outline)),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: huntsProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : hunts.isEmpty
                        ? const Center(child: Text('Keine Missionen gefunden. Erstelle eine neue!'))
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 80, top: 8),
                            itemCount: hunts.length,
                            itemBuilder: (context, index) {
                              final hunt = hunts[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                child: Column(
                                  children: [
                                    ListTile(
                                      title: Text(hunt.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      subtitle: Text('${hunt.clues.length} Stationen'),
                                      trailing: const Icon(Icons.chevron_right),
                                      onTap: () => _navigateToDashboard(hunt),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          IconButton(onPressed: () => _navigateToMissionControl(hunt), tooltip: 'Kapitelübersicht', icon: const Icon(Icons.alt_route_outlined), iconSize: 20, visualDensity: VisualDensity.compact),
                                          IconButton(
                                            onPressed: () => _navigateToDashboard(hunt),
                                            tooltip: 'Stationen bearbeiten',
                                            icon: const Icon(Icons.settings),
                                            iconSize: 20,
                                            visualDensity: VisualDensity.compact,
                                          ),
                                          IconButton(onPressed: () => _exportHuntWithFeedback(hunt), tooltip: 'Mission teilen/exportieren', icon: const Icon(Icons.share, color: Colors.blue), iconSize: 20, visualDensity: VisualDensity.compact),
                                          IconButton(onPressed: () => _deleteHunt(hunt), tooltip: 'Mission löschen', icon: const Icon(Icons.delete, color: Colors.red), iconSize: 20, visualDensity: VisualDensity.compact),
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
                _navigateToNewHunt();
              } else if (value == 'import') {
                _importHunt();
              } else if (value == 'ai') {
                _navigateToAiGenerator();
              }
            },
            child: AppButton(
              onPressed: null,
              child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add), SizedBox(width: 8), Text('Hinzufügen')]),
            ),
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'new', child: ListTile(leading: Icon(Icons.add), title: Text('Neue Mission erstellen'))),
              const PopupMenuItem<String>(value: 'import', child: ListTile(leading: Icon(Icons.file_download), title: Text('Mission importieren'))),
              const PopupMenuItem<String>(value: 'ai', child: ListTile(leading: Icon(Icons.auto_awesome), title: Text('KI-Mission erstellen'))),
            ],
          ),
        );
      },
    );
  }
}
