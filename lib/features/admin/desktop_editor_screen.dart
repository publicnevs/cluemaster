// lib/features/admin/desktop_editor_screen.dart

import 'package:clue_master/data/models/item.dart';
import 'package:clue_master/features/admin/state/clue_editor_model.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'package:clue_master/core/services/ai_prompt_library.dart';
import 'package:clue_master/features/admin/widgets/flowchart_panel.dart';
import 'package:clue_master/features/admin/widgets/geofence_editor_panel.dart';
import 'package:clue_master/features/admin/widgets/item_editor_panel.dart';
import 'package:clue_master/features/admin/widgets/map_view_panel.dart';
import 'package:clue_master/features/admin/widgets/station_editor_panel.dart';
import 'package:clue_master/features/admin/widgets/hunt_settings_panel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/desktop_editor_provider.dart';

class DesktopEditorScreen extends StatefulWidget {
  const DesktopEditorScreen({super.key});

  @override
  State<DesktopEditorScreen> createState() => _DesktopEditorScreenState();
}

class _DesktopEditorScreenState extends State<DesktopEditorScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  
  // Provider Instanzen für die aktuell ausgewählten Elemente
  HuntProvider? _currentHuntProvider;
  ClueEditorModel? _currentClueEditorModel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _currentHuntProvider?.dispose();
    _currentClueEditorModel?.dispose();
    super.dispose();
  }

  // Methode zum Erstellen/Aktualisieren der HuntProvider Instanz
  HuntProvider _getOrCreateHuntProvider(hunt) {
    if (_currentHuntProvider == null) {
      _currentHuntProvider = HuntProvider();
      _currentHuntProvider!.loadHunt(hunt);
    }
    return _currentHuntProvider!;
  }

  // Methode zum Erstellen/Aktualisieren der ClueEditorModel Instanz
  ClueEditorModel _getOrCreateClueEditorModel(clue) {
    if (_currentClueEditorModel == null) {
      _currentClueEditorModel = ClueEditorModel();
      _currentClueEditorModel!.initialize(clue);
    }
    return _currentClueEditorModel!;
  }

  Future<void> _createNewMission(BuildContext context) async {
    final desktopProvider = context.read<DesktopEditorProvider>();
    final nameController = TextEditingController();
    final archetypes = AiPromptLibrary.archetypePrompts.keys.toList();
    String? selectedArchetype = archetypes.isNotEmpty ? archetypes.first : null;

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Neue Mission erstellen'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(hintText: 'Name der Mission'),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Wähle einen Archetyp'),
                  dropdownColor: Theme.of(context).colorScheme.primary, // Hintergrundfarbe des Dropdowns
                  value: selectedArchetype,
                  items: archetypes.map((archetype) => DropdownMenuItem(
                    value: archetype,
                    child: Text(
                      archetype,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary, // Textfarbe im Dropdown
                      ),
                    ),
                  )).toList(),
                  onChanged: (newValue) => setDialogState(() => selectedArchetype = newValue),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
              FilledButton(
                onPressed: () {
                  if (nameController.text.trim().isNotEmpty && selectedArchetype != null) {
                    Navigator.pop(context, {
                      'name': nameController.text.trim(),
                      'archetype': selectedArchetype!,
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

    if (result != null && result['name'] != null && result['archetype'] != null) {
      final newHuntProvider = HuntProvider();
      await newHuntProvider.createNewHunt(
        result['name']!,
        archetype: result['archetype']!,
        ageGroup: 'Erwachsene (ab 18 Jahre)',
        numberOfStations: 3,
      );

      await desktopProvider.loadHunts();
      desktopProvider.selectHuntByName(result['name']!);
      
      // Provider zurücksetzen, damit neue Mission geladen wird
      _currentHuntProvider?.dispose();
      _currentHuntProvider = null;
      _currentClueEditorModel?.dispose();
      _currentClueEditorModel = null;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ClueMaster - Mission Editor (Desktop)'),
      ),
      body: Row(
        children: [
          SizedBox(
            width: 280,
            child: Column(
              children: [
                Expanded(flex: 1, child: _buildMissionListPanel()),
                const Divider(height: 1),
                Expanded(flex: 2, child: _buildMissionElementsPanel()),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(flex: 5, child: _buildMainEditorPanel()),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(child: _buildMapPanel()),
                const Divider(height: 1),
                Expanded(child: _buildFlowPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionListPanel() {
    final provider = context.watch<DesktopEditorProvider>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Missionen', style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: 'Neue Mission erstellen',
                onPressed: () => _createNewMission(context),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.hunts.isEmpty
                  ? const Center(child: Text('Keine Missionen gefunden.'))
                  : ListView.builder(
                      itemCount: provider.hunts.length,
                      itemBuilder: (context, index) {
                        final hunt = provider.hunts[index];
                        final isSelected = provider.selectedHunt?.name == hunt.name;
                        return ListTile(
                          title: Text(hunt.name),
                          selected: isSelected,
                          selectedTileColor: Theme.of(context).colorScheme.primary.withAlpha(51),
                          onTap: () {
                            // Provider zurücksetzen wenn neue Mission ausgewählt wird
                            if (provider.selectedHunt?.name != hunt.name) {
                              _currentHuntProvider?.dispose();
                              _currentHuntProvider = null;
                              _currentClueEditorModel?.dispose();
                              _currentClueEditorModel = null;
                            }
                            provider.selectHunt(hunt);
                          },
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildMissionElementsPanel() {
    final provider = context.watch<DesktopEditorProvider>();
    final selectedHunt = provider.selectedHunt;

    if (selectedHunt == null) {
      return _buildPlaceholderPanel('Elemente der Mission', icon: Icons.account_tree_outlined);
    }

    final clues = selectedHunt.clues.values.toList()..sort((a, b) => a.code.compareTo(b.code));
    final geofences = [...selectedHunt.geofenceTriggers]..sort((a, b) => a.id.compareTo(b.id));
    final items = selectedHunt.items.values.toList()..sort((a, b) => a.name.compareTo(b.name));

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: [
            Tab(child: Text('Stationen (${clues.length})')),
            Tab(child: Text('Geofences (${geofences.length})')),
            Tab(child: Text('Items (${items.length})')),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              ListView.builder(
                itemCount: clues.length,
                itemBuilder: (context, index) {
                  final clue = clues[index];
                  final isSelected = provider.selectedClue?.code == clue.code;
                  return ListTile(
                    title: Text(clue.name ?? clue.code),
                    subtitle: Text(clue.code),
                    dense: true,
                    selected: isSelected,
                    selectedTileColor: Theme.of(context).colorScheme.primary.withAlpha(51),
                    onTap: () {
                      // ClueEditorModel zurücksetzen wenn neue Station ausgewählt wird
                      if (provider.selectedClue?.code != clue.code) {
                        _currentClueEditorModel?.dispose();
                        _currentClueEditorModel = null;
                      }
                      provider.selectClue(clue);
                    },
                  );
                },
              ),
              ListView.builder(
                itemCount: geofences.length,
                itemBuilder: (context, index) {
                  final geofence = geofences[index];
                  final isSelected = provider.selectedGeofence?.id == geofence.id;
                  return ListTile(
                    title: Text(geofence.id),
                    subtitle: Text(geofence.message, maxLines: 1, overflow: TextOverflow.ellipsis),
                    dense: true,
                    selected: isSelected,
                    selectedTileColor: Theme.of(context).colorScheme.primary.withAlpha(51),
                    onTap: () => provider.selectGeofence(geofence),
                  );
                },
              ),
              ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isSelected = provider.selectedItem?.id == item.id;
                  return ListTile(
                    title: Text(item.name),
                    subtitle: Text(item.id),
                    dense: true,
                    selected: isSelected,
                    selectedTileColor: Theme.of(context).colorScheme.primary.withAlpha(51),
                    onTap: () => provider.selectItem(item),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMainEditorPanel() {
    final desktopProvider = context.watch<DesktopEditorProvider>();
    final selectedHunt = desktopProvider.selectedHunt;

    if (desktopProvider.selectedClue != null && selectedHunt != null) {
      final huntProvider = _getOrCreateHuntProvider(selectedHunt);
      final clueEditorModel = _getOrCreateClueEditorModel(desktopProvider.selectedClue!);
      
      return MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: desktopProvider),
          ChangeNotifierProvider.value(value: huntProvider),
          ChangeNotifierProvider.value(value: clueEditorModel),
        ],
        child: StationEditorPanel(
          key: ValueKey('${selectedHunt.name}-${desktopProvider.selectedClue!.code}'),
          clue: desktopProvider.selectedClue!,
          hunt: selectedHunt,
        ),
      );
    }

    if (desktopProvider.selectedGeofence != null && selectedHunt != null) {
      final huntProvider = _getOrCreateHuntProvider(selectedHunt);
      
      return ChangeNotifierProvider.value(
        value: huntProvider,
        child: GeofenceEditorPanel(
          key: ValueKey('${selectedHunt.name}-${desktopProvider.selectedGeofence!.id}'),
          trigger: desktopProvider.selectedGeofence!,
          hunt: selectedHunt,
        ),
      );
    }

    if (desktopProvider.selectedItem != null && selectedHunt != null) {
      final huntProvider = _getOrCreateHuntProvider(selectedHunt);
      
      return ChangeNotifierProvider.value(
        value: huntProvider,
        child: ItemEditorPanel(
          key: ValueKey('${selectedHunt.name}-${desktopProvider.selectedItem!.id}'),
          item: desktopProvider.selectedItem!,
          hunt: selectedHunt,
        ),
      );
    }

    if (selectedHunt != null) {
      final huntProvider = _getOrCreateHuntProvider(selectedHunt);
      
      return ChangeNotifierProvider.value(
        value: huntProvider,
        child: HuntSettingsPanel(
          key: ValueKey('${selectedHunt.name}-settings'),
        ),
      );
    }
    
    return _buildPlaceholderPanel('Keine Mission ausgewählt', icon: Icons.edit_note, isMain: true);
  }

  Widget _buildMapPanel() {
    final selectedHunt = context.watch<DesktopEditorProvider>().selectedHunt;
    return Column(
       crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'Kartenansicht',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: MapViewPanel(
            key: ValueKey(selectedHunt?.name ?? 'no-hunt'),
            hunt: selectedHunt
          ),
        ),
      ],
    );
  }

  Widget _buildFlowPanel() {
    final selectedHunt = context.watch<DesktopEditorProvider>().selectedHunt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'Flow-Ansicht',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: FlowchartPanel(
            key: ValueKey(selectedHunt?.name ?? 'no-hunt-flow'),
            hunt: selectedHunt
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderPanel(String title, {required IconData icon, bool isMain = false}) {
    return Container(
      color: isMain ? Colors.transparent : Theme.of(context).colorScheme.surfaceContainer,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: isMain ? 48 : 32, color: Colors.grey),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}