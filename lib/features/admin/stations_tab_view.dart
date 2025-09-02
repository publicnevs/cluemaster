// lib/features/admin/stations_tab_view.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/clue.dart';
import 'state/hunt_provider.dart';
import 'widgets/station_card.dart';
import 'clue_test_screen.dart';

class StationsTabView extends StatelessWidget {
  const StationsTabView({super.key});

  @override
  Widget build(BuildContext context) {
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
                    title: Text('Fehler: Station $code nicht gefunden!')));
          }

          final isFixed =
              code.toUpperCase() == 'STARTX' || clue.isFinalClue;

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
                // KORREKTUR: onEdit ruft keine Methode mehr auf, da der alte Editor nicht mehr existiert.
                // Wir übergeben eine leere Funktion, um den Fehler zu beheben.
                onEdit: () {
                  // Diese Funktion ist im Kontext des alten Dashboards jetzt leer.
                  // Die Bearbeitung findet im neuen Desktop-Editor statt.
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