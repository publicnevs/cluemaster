// lib/features/admin/desktop_editor_screen.dart

import 'package:clue_master/data/models/item.dart';
import 'package:clue_master/features/admin/state/clue_editor_model.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'package:clue_master/core/services/ai_prompt_library.dart';
import 'package:clue_master/features/admin/widgets/flowchart_panel.dart';
import 'package:clue_master/features/admin/widgets/geofence_editor_panel.dart'; // KORREKTUR: Fehlender Import
import 'package:clue_master/features/admin/widgets/item_editor_panel.dart';       // KORREKTUR: Fehlender Import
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _createNewMission(BuildContext context) async {
    final desktopProvider = context.read<DesktopEditorProvider>();
    final nameController = TextEditingController();
    final archetypes = AiPromptLibrary.archetypePrompts.keys.toList();
    String? selectedArchetype = archetypes.isNotEmpty ? archetypes.first : null;

    final newHuntName = await showDialog<String>(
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
                  value: selectedArchetype,
                  items: archetypes.map((archetype) => DropdownMenuItem(value: archetype, child: Text(archetype))).toList(),
                  onChanged: (newValue) => setDialogState(() => selectedArchetype = newValue),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
              FilledButton(
                onPressed: () {
                  if (nameController.text.trim().isNotEmpty) {
                    Navigator.pop(context, nameController.text.trim());
                  }
                },
                child: const Text('Erstellen'),
              ),
            ],
          );
        },
      ),
    );

    if (newHuntName != null && selectedArchetype != null) {
      final tempHuntProvider = HuntProvider();
      await tempHuntProvider.createNewHunt(
        newHuntName,
        // HIER IST DIE KORREKTUR:
        archetype: selectedArchetype!, // Das '!' sagt dem Compiler "Ich weiß, es ist nicht null."
        ageGroup: 'Erwachsene (ab 18 Jahre)',
        numberOfStations: 3,
      );

      await desktopProvider.loadHunts();
      desktopProvider.selectHuntByName(newHuntName);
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
                          onTap: () => provider.selectHunt(hunt),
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
    final geofences = selectedHunt.geofenceTriggers..sort((a, b) => a.id.compareTo(b.id));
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
                    onTap: () => provider.selectClue(clue),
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
      return MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: desktopProvider),
          ChangeNotifierProvider(create: (_) => HuntProvider()..loadHunt(selectedHunt)),
          ChangeNotifierProvider(create: (_) => ClueEditorModel()..initialize(desktopProvider.selectedClue!)),
        ],
        child: StationEditorPanel(
          // KORREKTUR 1: Eindeutigen Key für das Station-Panel hinzufügen
          key: ValueKey(desktopProvider.selectedClue!.code),
          clue: desktopProvider.selectedClue!,
          hunt: selectedHunt,
        ),
      );
    }

    if (desktopProvider.selectedGeofence != null && selectedHunt != null) {
      return ChangeNotifierProvider(
        create: (_) => HuntProvider()..loadHunt(selectedHunt),
        child: GeofenceEditorPanel(
          // KORREKTUR 2: Eindeutigen Key für das Geofence-Panel hinzufügen
          key: ValueKey(desktopProvider.selectedGeofence!.id),
          trigger: desktopProvider.selectedGeofence!,
          hunt: selectedHunt,
        ),
      );
    }

    if (desktopProvider.selectedItem != null && selectedHunt != null) {
      return ChangeNotifierProvider(
        create: (_) => HuntProvider()..loadHunt(selectedHunt),
        child: ItemEditorPanel(
          // KORREKTUR 3: Eindeutigen Key für das Item-Panel hinzufügen
          key: ValueKey(desktopProvider.selectedItem!.id),
          item: desktopProvider.selectedItem!,
          hunt: selectedHunt,
        ),
      );
    }

    if (selectedHunt != null) {
       return ChangeNotifierProvider(
        create: (_) => HuntProvider()..loadHunt(selectedHunt),
        child: const HuntSettingsPanel(),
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
          child: MapViewPanel(hunt: selectedHunt),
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
          child: FlowchartPanel(hunt: selectedHunt),
        ),
      ],
    );
  }

  Widget _buildPlaceholderPanel(String title, {required IconData icon, bool isMain = false}) {
    return Container(
      // KORREKTUR: Veraltete Farbe ersetzt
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