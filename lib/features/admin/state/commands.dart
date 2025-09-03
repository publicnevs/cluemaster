// lib/features/admin/state/commands.dart

import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'command_history.dart'; // Stellt sicher, dass die "Command" Basisklasse bekannt ist

/// Ein Befehl, der die Aktualisierung einer einzelnen Station kapselt.
class UpdateClueCommand implements Command {
  final HuntProvider _huntProvider;
  final String _oldCode;
  final Clue _oldClue;
  final Clue _newClue;

  UpdateClueCommand(this._huntProvider, this._oldCode, this._oldClue, this._newClue);

  @override
  void execute() {
    _apply(_oldCode, _newClue);
  }

  @override
  void undo() {
    _apply(_newClue.code, _oldClue);
  }

  /// Die eigentliche Logik, die in beide Richtungen funktioniert.
  void _apply(String codeToRemove, Clue clueToAdd) {
    final hunt = _huntProvider.hunt;
    
    // 1. Station aus der Map und der Reihenfolge entfernen
    hunt.clues.remove(codeToRemove);
    hunt.clueOrder.remove(codeToRemove);

    // 2. Neue/Alte Station hinzufügen
    hunt.clues[clueToAdd.code] = clueToAdd;
    // (Die Reihenfolge wird durch saveChanges() neu sortiert, falls nötig)

    // 3. Referenzen in anderen Stationen aktualisieren
    hunt.clues.forEach((key, clue) {
      if (clue.nextClueCode == codeToRemove) {
        hunt.clues[key] = clue.copyWith(nextClueCode: clueToAdd.code);
      }
      if (clue.decisionNextClueCodes?.contains(codeToRemove) ?? false) {
        final newDecisionCodes = clue.decisionNextClueCodes!
            .map((c) => c == codeToRemove ? clueToAdd.code : c)
            .toList();
        hunt.clues[key] = clue.copyWith(decisionNextClueCodes: newDecisionCodes);
      }
    });
    
    // Stellt sicher, dass die Änderungen gespeichert und die UI benachrichtigt wird.
    _huntProvider.saveChanges();
  }
}