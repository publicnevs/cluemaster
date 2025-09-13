// lib/features/admin/stations_tab_view.dart

import 'package:clue_master/data/models/library_component.dart';
import 'package:clue_master/features/admin/library/library_browser_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/clue.dart';
import 'state/clue_editor_model.dart';
import 'state/hunt_provider.dart';
import 'widgets/station_card.dart';
import 'clue_test_screen.dart';
import 'widgets/station_editor_panel.dart';

class StationsTabView extends StatelessWidget {
  const StationsTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final huntProvider = Provider.of<HuntProvider>(context);
    final hunt = huntProvider.hunt;

    return Scaffold(
      body: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 80),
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
                onEdit: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MultiProvider(
                        providers: [
                          ChangeNotifierProvider.value(value: huntProvider),
                          ChangeNotifierProvider(
                            create: (_) => ClueEditorModel()..initialize(clue),
                          ),
                        ],
                        child: StationEditorPanel(
                          clue: clue,
                          hunt: hunt,
                          onChanged: () {},
                          onSave: () {},
                        ),
                      ),
                    ),
                  );
                },
                onTest: () => _testStation(context, huntProvider, clue),
                onDuplicate: () => huntProvider.duplicateStation(clue),
                onDelete: () => _deleteStation(context, huntProvider, code),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(context, huntProvider),
    );
  }

  Widget _buildFloatingActionButton(BuildContext context, HuntProvider huntProvider) {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'new') {
          huntProvider.addNewStationToEnd();
        } else if (value == 'import') {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LibraryBrowserScreen(
                // *** HIER IST DIE ANPASSUNG FÜR DEN FILTER ***
                requiredComponentType: LibraryComponentType.station,
                onImportSelected: (component) {
                  // *** HIER IST DIE KORREKTUR FÜR DEN BUILD-FEHLER ***
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (component.type == LibraryComponentType.station) {
                      huntProvider.importComponent(component);
                       ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${component.displayName} importiert!'), backgroundColor: Colors.green),
                      );
                    } else {
                       ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fehler: Kann nur Stationen hier importieren.'), backgroundColor: Colors.orange),
                      );
                    }
                  });
                },
              ),
            ),
          );
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'new',
          child: ListTile(
            leading: Icon(Icons.add),
            title: Text('Neue Station erstellen'),
          ),
        ),
        const PopupMenuItem<String>(
          value: 'import',
          child: ListTile(
            leading: Icon(Icons.download_for_offline_outlined),
            title: Text('Aus Bibliothek importieren'),
          ),
        ),
      ],
      child: const FloatingActionButton.extended(
        onPressed: null,
        label: Text('Hinzufügen'),
        icon: Icon(Icons.add),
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
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
              child: const Text('Löschen')),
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

