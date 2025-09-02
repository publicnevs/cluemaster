// lib/features/admin/desktop_editor_screen.dart

import 'package:clue_master/features/admin/state/clue_editor_model.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'package:clue_master/features/admin/widgets/flowchart_panel.dart';
import 'package:clue_master/features/admin/widgets/map_view_panel.dart';
import 'package:clue_master/features/admin/widgets/station_editor_panel.dart';
import 'package:clue_master/features/admin/widgets/hunt_settings_panel.dart'; // NEUER IMPORT
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/desktop_editor_provider.dart';

class DesktopEditorScreen extends StatefulWidget {
  const DesktopEditorScreen({super.key});

  @override
  State<DesktopEditorScreen> createState() => _DesktopEditorScreenState();
}

class _DesktopEditorScreenState extends State<DesktopEditorScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ClueMaster - Mission Editor (Desktop)'),
      ),
      body: Row(
        children: [
          // Panel 1: Projekt-Explorer
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Expanded(flex: 1, child: _buildMissionListPanel()),
                const Divider(height: 1),
                Expanded(flex: 2, child: _buildMissionElementsPanel()),
              ],
            ),
          ),
          const VerticalDivider(width: 1),

          // Panel 2: Haupt-Arbeitsbereich
          Expanded(
            flex: 5,
            child: _buildMainEditorPanel(),
          ),
          const VerticalDivider(width: 1),

          // Panel 3: Kontext-Ansicht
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
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.hunts.isEmpty) {
      return const Center(child: Text('Keine Missionen gefunden.'));
    }
    return ListView.builder(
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
    );
  }

  Widget _buildMissionElementsPanel() {
    final provider = context.watch<DesktopEditorProvider>();
    final selectedHunt = provider.selectedHunt;

    if (selectedHunt == null) {
      return _buildPlaceholderPanel('Elemente der Mission', icon: Icons.account_tree_outlined);
    }
    final clues = selectedHunt.clues.values.toList();
    clues.sort((a, b) => a.code.compareTo(b.code));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text('Stationen (${clues.length})', style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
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
        ),
      ],
    );
  }

  Widget _buildMainEditorPanel() {
    final desktopProvider = context.watch<DesktopEditorProvider>();
    final selectedClue = desktopProvider.selectedClue;
    final selectedHunt = desktopProvider.selectedHunt;

    // Wenn eine Station ausgewählt ist, zeige den StationEditorPanel
    if (selectedClue != null && selectedHunt != null) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: desktopProvider),
          ChangeNotifierProvider(
            create: (_) => HuntProvider()..loadHunt(selectedHunt),
          ),
          ChangeNotifierProvider(
            create: (_) => ClueEditorModel()..initialize(selectedClue),
          ),
        ],
        child: StationEditorPanel(
          clue: selectedClue,
          hunt: selectedHunt,
        ),
      );
    }

    // Wenn keine Station, aber eine Mission ausgewählt ist, zeige den HuntSettingsPanel
    if (selectedHunt != null) {
       return ChangeNotifierProvider(
        create: (_) => HuntProvider()..loadHunt(selectedHunt),
        child: const HuntSettingsPanel(),
      );
    }

    // Ansonsten zeige einen Platzhalter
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
      color: isMain ? Colors.transparent : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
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