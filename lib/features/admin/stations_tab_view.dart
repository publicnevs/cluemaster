// lib/features/admin/stations_tab_view.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/clue.dart';
import 'state/hunt_provider.dart';
import 'admin_editor_screen.dart';
import 'state/clue_editor_model.dart';
import 'widgets/station_card.dart';

class StationsTabView extends StatelessWidget {
  const StationsTabView({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the HuntProvider from the widget tree.
    final huntProvider = Provider.of<HuntProvider>(context);
    final hunt = huntProvider.hunt;

    return Scaffold(
      body: ReorderableListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: hunt.clueOrder.length,
        // Call the onReorder method from the provider.
        onReorder: huntProvider.onReorder,
        itemBuilder: (context, index) {
          final code = hunt.clueOrder[index];
          final clue = hunt.clues[code];

          if (clue == null) {
            return Card(
                key: ValueKey(code),
                child: ListTile(
                    title: Text('Fehler: Station $code nicht gefunden!')));
          }

          final isFixed =
              code.toUpperCase() == 'STARTX' || code.toUpperCase() == 'FINALE';

          return Column(
            key: ValueKey(code),
            children: [
              if (index > 0)
                _buildInsertStationButton(context, huntProvider, index),
              StationCard(
                clue: clue,
                allClueCodes: hunt.clues.keys.toList(),
                isDuplicateCode: false, // This should be handled by the provider
                isDeadEnd: huntProvider.deadEndCodes.contains(code),
                isUnreachable: huntProvider.unreachableCodes.contains(code),
                canDrag: !isFixed,
                onNameChanged: (newName) {
                  // This logic will be moved to the provider later.
                  final clueJson = clue.toJson();
                  clueJson['name'] = newName;
                  final updatedClue = Clue.fromJson(clue.code, clueJson);
                  hunt.clues[clue.code] = updatedClue;
                  huntProvider.saveChanges();
                },
                onNextClueChanged: (nextCode) {
                  // This logic will be moved to the provider later.
                  final clueJson = clue.toJson();
                  clueJson['nextClueCode'] = nextCode;
                  final updatedClue = Clue.fromJson(clue.code, clueJson);
                  hunt.clues[clue.code] = updatedClue;
                  huntProvider.saveChanges();
                },
                onEdit: () => _openEditor(context, huntProvider, code),
                onDuplicate: () => huntProvider.duplicateStation(clue),
                onDelete: () => _deleteStation(context, huntProvider, code),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Call the addNewStationToEnd method from the provider.
        onPressed: huntProvider.addNewStationToEnd,
        icon: const Icon(Icons.add),
        label: const Text('Station hinzufügen'),
      ),
    );
  }

  /// Helper method to show the delete confirmation dialog.
  Future<void> _deleteStation(
      BuildContext context, HuntProvider provider, String code) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Station löschen?'),
        content: Text('Möchtest du die Station "$code" wirklich löschen?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Löschen'),
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent)),
        ],
      ),
    );
    if (confirm == true) {
      provider.deleteStation(code);
    }
  }

  /// Helper method to open the editor screen.
  void _openEditor(
      BuildContext context, HuntProvider provider, String code) async {
    // The logic for handling the result of the editor will be refactored later.
    await Navigator.push<Map<String, Clue>>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider, // Pass the existing provider
          child: ChangeNotifierProvider(
            create: (_) =>
                ClueEditorModel()..initialize(provider.hunt.clues[code]!),
            child: AdminEditorScreen(
              hunt: provider.hunt,
              codeToEdit: code,
              existingCodes: provider.hunt.clues.keys.toList(),
            ),
          ),
        ),
      ),
    );
    // After the editor is closed, we re-validate the stations.
    provider.validateStations();
  }

  /// Helper method to build the insert station button.
  Widget _buildInsertStationButton(
      BuildContext context, HuntProvider provider, int index) {
    return Center(
      child: IconButton(
        icon: const Icon(Icons.add_circle_outline,
            color: Colors.amber,
            size: 28),
        tooltip: 'Neue Station hier einfügen',
        onPressed: () => provider.insertNewStation(index),
      ),
    );
  }
}
