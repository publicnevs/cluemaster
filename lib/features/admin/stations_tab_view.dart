import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/clue.dart';
import 'state/hunt_provider.dart';
import 'state/clue_editor_model.dart';
import 'widgets/station_card.dart';
import 'clue_test_screen.dart';
import 'admin_editor_screen.dart';

class StationsTabView extends StatelessWidget {
  const StationsTabView({super.key});

  @override
  Widget build(BuildContext context) {
    // Greife auf den HuntProvider zu, der vom AdminDashboardScreen bereitgestellt wird.
    final huntProvider = Provider.of<HuntProvider>(context);
    final hunt = huntProvider.hunt;

    return Scaffold(
      body: ReorderableListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: hunt.clueOrder.length,
        onReorder: huntProvider.onReorder,
        itemBuilder: (context, index) {
          final code = hunt.clueOrder[index];
          final clue = hunt.clues[code];

          if (clue == null) {
            return Card(
                key: ValueKey(code),
                child: ListTile(
                    title: Text('Fehler: Station $code nicht gefunden!')),
                );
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
                allClueCodes: hunt.clueOrder,
                isDeadEnd: huntProvider.deadEndCodes.contains(code),
                isUnreachable: huntProvider.unreachableCodes.contains(code),
                canDrag: !isFixed,
                onNameChanged: (newName) =>
                    huntProvider.updateClueName(clue.code, newName),
                onNextClueChanged: (nextCode) =>
                    huntProvider.updateNextClueCode(clue.code, nextCode),
                onEdit: () async {
                  final result = await Navigator.push<Map<String, Clue>>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider.value(
                        value: huntProvider,
                        child: ChangeNotifierProvider(
                          create: (_) =>
                              ClueEditorModel()..initialize(clue),
                          child: AdminEditorScreen(
                            hunt: huntProvider.hunt,
                            codeToEdit: code,
                            existingCodes: huntProvider.hunt.clues.keys.toList(),
                          ),
                        ),
                      ),
                    ),
                  );
                  if (result != null) {
                    huntProvider.updateClue(code, result);
                  }
                },
                onTest: () => _testStation(context, huntProvider, clue),
                onDuplicate: () => huntProvider.duplicateStation(clue),
                onDelete: () => _deleteStation(context, huntProvider, code),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: huntProvider.addNewStationToEnd,
        icon: const Icon(Icons.add),
        label: const Text('Station hinzufügen'),
      ),
    );
  }

  /// Helper-Methode zum Anzeigen des Löschen-Dialogs.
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

  

  /// Helper-Methode zum Öffnen des Test-Screens.
  void _testStation(BuildContext context, HuntProvider provider, Clue clue) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClueTestScreen(
          hunt: provider.hunt,
          clue: clue,
        ),
      ),
    );
  }

  /// Helper-Methode zum Erstellen des "Einfügen"-Buttons.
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

