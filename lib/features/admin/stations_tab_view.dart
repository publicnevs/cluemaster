// lib/features/admin/stations_tab_view.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/code_generator_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import 'admin_editor_screen.dart';
import 'state/clue_editor_model.dart';
import 'widgets/station_card.dart';

class StationsTabView extends StatefulWidget {
  final Hunt hunt;
  final VoidCallback onHuntUpdated;

  const StationsTabView({
    super.key,
    required this.hunt,
    required this.onHuntUpdated,
  });

  @override
  State<StationsTabView> createState() => _StationsTabViewState();
}

class _StationsTabViewState extends State<StationsTabView> {
  late Hunt _currentHunt;
  final _huntRepository = HuntRepository();

  // State for validation
  Set<String> _deadEndCodes = {};
  Set<String> _unreachableCodes = {};

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
    // Initialisiere die Reihenfolge, falls sie leer oder inkonsistent ist
    _ensureClueOrder();
    _validateStations();
  }

  @override
  void didUpdateWidget(covariant StationsTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hunt != oldWidget.hunt) {
      setState(() {
        _currentHunt = widget.hunt;
        _ensureClueOrder();
        _validateStations();
      });
    }
  }

  void _ensureClueOrder() {
    final clueKeys = _currentHunt.clues.keys.toSet();
    final orderKeys = _currentHunt.clueOrder.toSet();

    // Wenn die Reihenfolge nicht mit den tatsächlichen Stationen übereinstimmt, neu generieren
    if (clueKeys.length != orderKeys.length || !clueKeys.containsAll(orderKeys)) {
      final sortedKeys = clueKeys.toList()
        ..sort((a, b) {
          if (a.toUpperCase() == 'STARTX') return -1;
          if (b.toUpperCase() == 'STARTX') return 1;
          if (a.toUpperCase() == 'FINALE') return 1;
          if (b.toUpperCase() == 'FINALE') return -1;
          return a.compareTo(b);
        });
      
      // Stelle sicher, dass STARTX und FINALE existieren und an den richtigen Stellen sind
      final hasStart = sortedKeys.any((k) => k.toUpperCase() == 'STARTX');
      final hasFinale = sortedKeys.any((k) => k.toUpperCase() == 'FINALE');

      if(hasStart) {
        sortedKeys.removeWhere((k) => k.toUpperCase() == 'STARTX');
        sortedKeys.insert(0, 'STARTX');
      }
       if(hasFinale) {
        sortedKeys.removeWhere((k) => k.toUpperCase() == 'FINALE');
        sortedKeys.add('FINALE');
      }

      _currentHunt.clueOrder.clear();
      _currentHunt.clueOrder.addAll(sortedKeys);
    }
  }

  void _validateStations() {
    final clues = _currentHunt.clues;
    final allCodes = clues.keys.toList();
    final allTargets = <String>{};

    for (var code in allCodes) {
      final clue = clues[code]!;
      if (clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty) {
        allTargets.add(clue.nextClueCode!);
      }
      if (clue.decisionNextClueCodes != null) {
        allTargets.addAll(clue.decisionNextClueCodes!.where((c) => c.isNotEmpty));
      }
    }

    setState(() {
      _deadEndCodes = allCodes.where((code) {
        final clue = clues[code]!;
        final hasNoTarget = (clue.nextClueCode == null || clue.nextClueCode!.isEmpty) &&
                            (clue.decisionNextClueCodes == null || clue.decisionNextClueCodes!.every((c) => c.isEmpty));
        return !clue.isFinalClue && hasNoTarget;
      }).toSet();

      _unreachableCodes = allCodes
          .where((code) => !allTargets.contains(code) && code.toUpperCase() != 'STARTX')
          .toSet();
    });
  }

  Future<void> _saveChanges() async {
    final allHunts = await _huntRepository.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == _currentHunt.name);
    if (index != -1) {
      // Stelle sicher, dass das Hunt-Objekt mit der aktualisierten clueOrder gespeichert wird
      final huntToSave = Hunt.fromJson(_currentHunt.toJson());
      huntToSave.clueOrder.clear();
      huntToSave.clueOrder.addAll(_currentHunt.clueOrder);
      allHunts[index] = huntToSave;

      await _huntRepository.saveHunts(allHunts);
    }
    _validateStations();
    widget.onHuntUpdated();
  }

  void _addNewStationToEnd() {
    // Fügt vor der FINALE-Station ein, falls vorhanden
    final finaleIndex = _currentHunt.clueOrder.indexWhere((c) => c.toUpperCase() == 'FINALE');
    _insertNewStation(finaleIndex != -1 ? finaleIndex : _currentHunt.clueOrder.length);
  }

  void _insertNewStation(int index) {
    final newCode = CodeGeneratorService.generateUniqueCode(_currentHunt.clues.keys.toList());
    final newClue = Clue(code: newCode, name: 'Neue Station', type: 'text', content: 'Inhalt...');
    setState(() {
      _currentHunt.clues[newCode] = newClue;
      _currentHunt.clueOrder.insert(index, newCode);
    });
    _saveChanges();
  }

  void _deleteStation(String code) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Station löschen?'),
        content: Text('Möchtest du die Station "$code" wirklich löschen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Löschen'), style: TextButton.styleFrom(foregroundColor: Colors.redAccent)),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        _currentHunt.clues.remove(code);
        _currentHunt.clueOrder.remove(code);
      });
      _saveChanges();
    }
  }

  void _duplicateStation(Clue clueToDuplicate) {
    final newCode = CodeGeneratorService.generateUniqueCode(_currentHunt.clues.keys.toList());
    final clueJson = clueToDuplicate.toJson();
    clueJson['name'] = '${clueToDuplicate.name ?? clueToDuplicate.code} (Kopie)';
    final newClue = Clue.fromJson(newCode, clueJson);
    
    setState(() {
      final originalIndex = _currentHunt.clueOrder.indexOf(clueToDuplicate.code);
      _currentHunt.clues[newCode] = newClue;
      _currentHunt.clueOrder.insert(originalIndex + 1, newCode);
    });
    _saveChanges();
  }
  
  void _onReorder(int oldIndex, int newIndex) {
    // STARTX (Index 0) und FINALE (letzter Index) sind fixiert
    final finalIndex = _currentHunt.clueOrder.length - 1;
    if (oldIndex == 0 || oldIndex == finalIndex) return;
    // Verhindern, dass etwas an die erste oder nach der letzten Position verschoben wird
    if (newIndex == 0 || newIndex > finalIndex) return;
    
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _currentHunt.clueOrder.removeAt(oldIndex);
      _currentHunt.clueOrder.insert(newIndex, item);
    });
    _saveChanges();
  }
  
  void _openEditor(String code) async {
     final result = await Navigator.push<Map<String, Clue>>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => ClueEditorModel()
            ..initialize(_currentHunt.clues[code]!),
          child: AdminEditorScreen(
            hunt: _currentHunt,
            codeToEdit: code,
            existingCodes: _currentHunt.clues.keys.toList(),
          ),
        ),
      ),
    );

    if (result != null && mounted) {
      final updatedClues = Map<String, Clue>.from(_currentHunt.clues);
      final newCode = result.keys.first;

      if (newCode != code) {
        updatedClues.remove(code);
        final index = _currentHunt.clueOrder.indexOf(code);
        if(index != -1) {
          _currentHunt.clueOrder[index] = newCode;
        }
      }
      updatedClues.addAll(result);
      setState(() {
        _currentHunt.clues = updatedClues;
      });
      _saveChanges();
    }
  }

  Widget _buildInsertStationButton(int index) {
    return Center(
      child: IconButton(
        icon: const Icon(Icons.add_circle_outline, color: Colors.amber, size: 28),
        tooltip: 'Neue Station hier einfügen',
        onPressed: () => _insertNewStation(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ReorderableListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _currentHunt.clueOrder.length,
        onReorder: _onReorder,
        itemBuilder: (context, index) {
          final code = _currentHunt.clueOrder[index];
          final clue = _currentHunt.clues[code];

          if (clue == null) {
            // Fallback, falls ein Code in der Order-Liste ist, aber nicht in der Map
            return Card(key: ValueKey(code), child: ListTile(title: Text('Fehler: Station $code nicht gefunden!')));
          }

          final isFixed = code.toUpperCase() == 'STARTX' || code.toUpperCase() == 'FINALE';

          return Column(
            key: ValueKey(code), // Wichtig für ReorderableListView
            children: [
              // Zeige den Einfüge-Button nur zwischen den Karten und nicht vor der ersten
              if(index > 0)
                _buildInsertStationButton(index),

              StationCard(
                clue: clue,
                allClueCodes: _currentHunt.clues.keys.toList(),
                isDuplicateCode: false,
                isDeadEnd: _deadEndCodes.contains(code),
                isUnreachable: _unreachableCodes.contains(code),
                canDrag: !isFixed,
                onNameChanged: (newName) {
                    final clueJson = clue.toJson();
                    clueJson['name'] = newName;
                    final updatedClue = Clue.fromJson(clue.code, clueJson);
                    setState(() => _currentHunt.clues[clue.code] = updatedClue);
                    _saveChanges();
                },
                onNextClueChanged: (nextCode) {
                    final clueJson = clue.toJson();
                    clueJson['nextClueCode'] = nextCode;
                    final updatedClue = Clue.fromJson(clue.code, clueJson);
                    setState(() => _currentHunt.clues[clue.code] = updatedClue);
                    _saveChanges();
                },
                onEdit: () => _openEditor(code),
                onDuplicate: () => _duplicateStation(clue),
                onDelete: () => _deleteStation(code),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewStationToEnd,
        icon: const Icon(Icons.add),
        label: const Text('Station hinzufügen'),
      ),
    );
  }
}