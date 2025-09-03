// lib/features/admin/desktop_editor_screen.dart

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
import 'package:multi_split_view/multi_split_view.dart';
import 'package:provider/provider.dart';
import 'state/desktop_editor_provider.dart';

/// Der Hauptbildschirm für den Desktop-Editor.
///
/// Diese Ansicht ist für breite Bildschirme optimiert und verwendet ein
/// [MultiSplitView], um mehrere Panels gleichzeitig anzuzeigen:
/// - Eine Liste aller Missionen.
/// - Eine Liste der Elemente der ausgewählten Mission (Stationen, Geofences, Items).
/// - Ein Haupt-Editor-Panel, das den Inhalt des ausgewählten Elements anzeigt.
/// - Eine Kartenansicht und eine Flowchart-Ansicht.
class DesktopEditorScreen extends StatefulWidget {
  /// Erstellt eine Instanz von [DesktopEditorScreen].
  const DesktopEditorScreen({super.key});

  @override
  State<DesktopEditorScreen> createState() => _DesktopEditorScreenState();
}

class _DesktopEditorScreenState extends State<DesktopEditorScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final MultiSplitViewController _splitController = MultiSplitViewController();
  final TextEditingController _filterController = TextEditingController();

  HuntProvider? _currentHuntProvider;
  ClueEditorModel? _currentClueEditorModel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _filterController.addListener(() {
      context.read<DesktopEditorProvider>().setFilterText(_filterController.text);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _splitController.dispose();
    _filterController.dispose();
    _currentHuntProvider?.dispose();
    _currentClueEditorModel?.dispose();
    super.dispose();
  }

  /// Holt oder erstellt einen [HuntProvider] für die ausgewählte Jagd.
  ///
  /// Stellt sicher, dass für jede ausgewählte Jagd nur eine Instanz des
  /// Providers existiert, um den Zustand effizient zu verwalten.
  HuntProvider _getOrCreateHuntProvider(hunt) {
    if (_currentHuntProvider == null || _currentHuntProvider!.hunt.name != hunt.name) {
      _currentHuntProvider?.dispose();
      _currentHuntProvider = HuntProvider()..loadHunt(hunt);
    }
    return _currentHuntProvider!;
  }

  /// Holt oder erstellt ein [ClueEditorModel] für den ausgewählten Hinweis.
  ClueEditorModel _getOrCreateClueEditorModel(clue) {
    if (_currentClueEditorModel == null || _currentClueEditorModel!.clue.code != clue.code) {
      _currentClueEditorModel?.dispose();
      _currentClueEditorModel = ClueEditorModel()..initialize(clue);
    }
    return _currentClueEditorModel!;
  }

  /// Öffnet einen Dialog zum Erstellen einer neuen Mission.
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
                  value: selectedArchetype,
                  items: archetypes.map((archetype) => DropdownMenuItem(
                    value: archetype,
                    child: Text(archetype),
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
      body: MultiSplitView(
        controller: _splitController,
        initialAreas: [
          Area(weight: 0.2, minimalSize: 250),
          Area(weight: 0.5, minimalSize: 400),
          Area(weight: 0.3, minimalSize: 300),
        ],
        children: [
          Column(
            children: [
              Expanded(flex: 1, child: _buildMissionListPanel()),
              const Divider(height: 1),
              Expanded(flex: 2, child: _buildMissionElementsPanel()),
            ],
          ),
          _buildMainEditorPanel(),
          Column(
            children: [
              Expanded(child: _buildMapPanel()),
              const Divider(height: 1),
              Expanded(child: _buildFlowPanel()),
            ],
          ),
        ],
      ),
    );
  }

  /// Baut das Panel zur Anzeige und Verwaltung der Missionsliste.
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
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.file_upload_outlined),
                    tooltip: 'Mission importieren',
                    onPressed: () => provider.importHunt(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.file_download_outlined),
                    tooltip: 'Ausgewählte Mission exportieren',
                    onPressed: provider.selectedHunt == null ? null : () => provider.exportHunt(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: 'Neue Mission erstellen',
                    onPressed: () => _createNewMission(context),
                  ),
                ],
              )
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

  /// Baut das Panel zur Anzeige der Elemente (Stationen, Geofences, Items) der ausgewählten Mission.
  Widget _buildMissionElementsPanel() {
    return Consumer<DesktopEditorProvider>(
      builder: (context, desktopProvider, child) {
        final selectedHunt = desktopProvider.selectedHunt;

        if (selectedHunt == null) {
          return _buildPlaceholderPanel('Elemente der Mission', icon: Icons.account_tree_outlined);
        }
        
        final huntProvider = _getOrCreateHuntProvider(selectedHunt);
        final filter = desktopProvider.filterText;

        final clues = selectedHunt.clues.values
            .where((c) => (c.name ?? c.code).toLowerCase().contains(filter) || c.code.toLowerCase().contains(filter))
            .toList()..sort((a, b) => a.code.compareTo(b.code));
        
        final geofences = selectedHunt.geofenceTriggers
            .where((g) => g.id.toLowerCase().contains(filter) || g.message.toLowerCase().contains(filter))
            .toList()..sort((a, b) => a.id.compareTo(b.id));

        final items = selectedHunt.items.values
            .where((i) => i.name.toLowerCase().contains(filter) || i.id.toLowerCase().contains(filter))
            .toList()..sort((a, b) => a.name.compareTo(b.name));

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _filterController,
                decoration: InputDecoration(
                  hintText: 'Elemente filtern...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _filterController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Filter löschen',
                          icon: const Icon(Icons.clear),
                          onPressed: () => _filterController.clear(),
                        )
                      : null,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const Divider(height: 1),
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
                  _buildElementList(
                    title: 'Stationen',
                    items: clues,
                    onAdd: () {
                      huntProvider.addNewStationToEnd();
                    },
                    itemBuilder: (context, index) {
                      final clue = clues[index];
                      final isSelected = desktopProvider.selectedClue?.code == clue.code;
                      
                      return ListTile(
                        title: Text(clue.name ?? clue.code),
                        subtitle: Text(clue.code),
                        dense: true,
                        selected: isSelected,
                        selectedTileColor: Theme.of(context).colorScheme.primary.withAlpha(51),
                        onTap: () {
                           if (desktopProvider.selectedClue?.code != clue.code) {
                             _currentClueEditorModel?.dispose();
                             _currentClueEditorModel = null;
                           }
                          desktopProvider.selectClue(clue);
                        },
                      );
                    },
                  ),
                  _buildElementList(
                    title: 'Geofences',
                    items: geofences,
                    onAdd: () {
                      final newGeofence = huntProvider.addNewGeofence();
                      desktopProvider.selectGeofence(newGeofence);
                    },
                    itemBuilder: (context, index) {
                      final geofence = geofences[index];
                      final isSelected = desktopProvider.selectedGeofence?.id == geofence.id;
                      return ListTile(
                        title: Text(geofence.id),
                        subtitle: Text(geofence.message, maxLines: 1, overflow: TextOverflow.ellipsis),
                        dense: true,
                        selected: isSelected,
                        selectedTileColor: Theme.of(context).colorScheme.primary.withAlpha(51),
                        onTap: () => desktopProvider.selectGeofence(geofence),
                      );
                    },
                  ),
                  _buildElementList(
                    title: 'Items',
                    items: items,
                    onAdd: () {
                      final newItem = huntProvider.addNewItem();
                      desktopProvider.selectItem(newItem);
                    },
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isSelected = desktopProvider.selectedItem?.id == item.id;
                      return ListTile(
                        title: Text(item.name),
                        subtitle: Text(item.id),
                        dense: true,
                        selected: isSelected,
                        selectedTileColor: Theme.of(context).colorScheme.primary.withAlpha(51),
                        onTap: () => desktopProvider.selectItem(item),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Eine Hilfsmethode zum Erstellen einer Liste von Elementen mit einem Titel und einem "Hinzufügen"-Button.
  Widget _buildElementList<T>({
    required String title,
    required List<T> items,
    required Widget Function(BuildContext, int) itemBuilder,
    required VoidCallback onAdd,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: '$title hinzufügen',
                onPressed: onAdd,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: itemBuilder,
          ),
        ),
      ],
    );
  }

  /// Baut das Haupt-Editor-Panel, das den Inhalt des aktuell ausgewählten Elements anzeigt.
  Widget _buildMainEditorPanel() {
    final desktopProvider = context.watch<DesktopEditorProvider>();
    final selectedHunt = desktopProvider.selectedHunt;

    if (selectedHunt == null) {
      return _buildPlaceholderPanel('Keine Mission ausgewählt', icon: Icons.edit_note, isMain: true);
    }
    
    if (desktopProvider.selectedClue != null) {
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

    if (desktopProvider.selectedGeofence != null) {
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

    if (desktopProvider.selectedItem != null) {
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

    final huntProvider = _getOrCreateHuntProvider(selectedHunt);
      
    return ChangeNotifierProvider.value(
      value: huntProvider,
      child: HuntSettingsPanel(
        key: ValueKey('${selectedHunt.name}-settings'),
      ),
    );
  }

  /// Baut das Panel, das die Kartenansicht enthält.
  Widget _buildMapPanel() {
    final selectedHunt = context.watch<DesktopEditorProvider>().selectedHunt;
    final huntProvider = selectedHunt != null ? _getOrCreateHuntProvider(selectedHunt) : null;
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
          child: huntProvider == null 
            ? const Center(child: Text("Keine Mission ausgewählt"))
            : ChangeNotifierProvider.value(
                value: huntProvider,
                child: MapViewPanel(
                  key: ValueKey(selectedHunt?.name ?? 'no-hunt'),
                  hunt: selectedHunt
                ),
              ),
        ),
      ],
    );
  }

  /// Baut das Panel, das die Flowchart-Ansicht enthält.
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

  /// Baut ein Platzhalter-Widget, das angezeigt wird, wenn kein Inhalt zum Bearbeiten ausgewählt ist.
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