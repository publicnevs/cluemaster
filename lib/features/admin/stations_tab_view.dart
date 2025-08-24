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
  Set<String> _duplicateCodes = {};
  Set<String> _deadEndCodes = {};
  Set<String> _unreachableCodes = {};

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
    _validateStations();
  }

  // When the parent dashboard refreshes the hunt, update this widget's state
  @override
  void didUpdateWidget(covariant StationsTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hunt != oldWidget.hunt) {
      setState(() {
        _currentHunt = widget.hunt;
        _validateStations();
      });
    }
  }

  /// Analyzes all stations and updates the validation sets.
  void _validateStations() {
    final clues = _currentHunt.clues;
    final allCodes = clues.keys.toList();
    final codeCounts = <String, int>{};
    final allTargets = <String>{};

    for (var code in allCodes) {
      codeCounts[code] = (codeCounts[code] ?? 0) + 1;
      final clue = clues[code]!;
      if (clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty) {
        allTargets.add(clue.nextClueCode!);
      }
      if (clue.decisionNextClueCodes != null) {
        allTargets.addAll(clue.decisionNextClueCodes!.where((c) => c.isNotEmpty));
      }
    }

    setState(() {
      _duplicateCodes = codeCounts.entries
          .where((e) => e.value > 1)
          .map((e) => e.key)
          .toSet();

      _deadEndCodes = allCodes.where((code) {
        final clue = clues[code]!;
        final hasNoTarget = (clue.nextClueCode == null || clue.nextClueCode!.isEmpty) &&
                            (clue.decisionNextClueCodes == null || clue.decisionNextClueCodes!.every((c) => c.isEmpty));
        return !clue.isFinalClue && hasNoTarget;
      }).toSet();

      _unreachableCodes = allCodes
          .where((code) => !allTargets.contains(code) && code != 'STARTX')
          .toSet();
    });
  }

  /// Saves the entire hunt object to the repository.
  Future<void> _saveChanges() async {
    final allHunts = await _huntRepository.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == _currentHunt.name);
    if (index != -1) {
      allHunts[index] = _currentHunt;
      await _huntRepository.saveHunts(allHunts);
    }
    _validateStations();
    widget.onHuntUpdated(); // Notify dashboard to refresh itself and other tabs
  }

  /// Adds a new station with a unique code.
  void _addNewStation() {
    final newCode = CodeGeneratorService.generateUniqueCode(_currentHunt.clues.keys.toList());
    final newClue = Clue(
      code: newCode,
      name: 'Neue Station',
      type: 'text',
      content: 'Dies ist eine neue Station.',
    );
    setState(() {
      _currentHunt.clues[newCode] = newClue;
    });
    _saveChanges();
  }

  /// Deletes a station after confirmation.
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
      });
      _saveChanges();
    }
  }

  /// Duplicates a station with a new unique code.
  void _duplicateStation(Clue clueToDuplicate) {
    final newCode = CodeGeneratorService.generateUniqueCode(_currentHunt.clues.keys.toList());
    final clueJson = clueToDuplicate.toJson();

    // Modify the JSON map before creating the new Clue object
    clueJson['name'] = '${clueToDuplicate.name ?? clueToDuplicate.code} (Kopie)';
    clueJson['solved'] = false;
    clueJson['hasBeenViewed'] = false;
    clueJson['viewedTimestamp'] = null;

    final newClue = Clue.fromJson(newCode, clueJson);
    
    setState(() {
      _currentHunt.clues[newCode] = newClue;
    });
    _saveChanges();
  }

  /// Opens the detailed editor screen for a specific station.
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
      // If the code was changed in the editor, remove the old entry
      if (result.keys.first != code) {
        updatedClues.remove(code);
      }
      updatedClues.addAll(result);
      setState(() {
        _currentHunt.clues = updatedClues;
      });
      _saveChanges();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Define a consistent order for the stations
    final stationOrder = ['STARTX', ..._currentHunt.clues.keys.where((k) => k != 'STARTX' && k != 'FINALE').toList()..sort(), 'FINALE'];
    final availableClues = stationOrder.where((code) => _currentHunt.clues.containsKey(code)).toList();

    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: availableClues.length,
        itemBuilder: (context, index) {
          final code = availableClues[index];
          final clue = _currentHunt.clues[code]!;
          
          return StationCard(
            key: ValueKey(clue.code), // Important for state management
            clue: clue,
            allClueCodes: _currentHunt.clues.keys.toList(),
            isDuplicateCode: _duplicateCodes.contains(code),
            isDeadEnd: _deadEndCodes.contains(code),
            isUnreachable: _unreachableCodes.contains(code),
            onNameChanged: (newName) {
              // CORRECT WAY: Create a new Clue object with the updated name
              final clueJson = clue.toJson();
              clueJson['name'] = newName;
              final updatedClue = Clue.fromJson(clue.code, clueJson);
              setState(() {
                _currentHunt.clues[clue.code] = updatedClue;
              });
              _saveChanges();
            },
            onNextClueChanged: (nextCode) {
              // CORRECT WAY: Create a new Clue object with the updated nextClueCode
              final clueJson = clue.toJson();
              clueJson['nextClueCode'] = nextCode;
              final updatedClue = Clue.fromJson(clue.code, clueJson);
              setState(() {
                _currentHunt.clues[clue.code] = updatedClue;
              });
              _saveChanges();
            },
            onEdit: () => _openEditor(code),
            onDuplicate: () => _duplicateStation(clue),
            onDelete: () => _deleteStation(code),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewStation,
        icon: const Icon(Icons.add),
        label: const Text('Neue Station'),
      ),
    );
  }
}
//