// lib/features/admin/state/command_history.dart

import 'package:flutter/foundation.dart';

/// Eine Vorlage für eine Aktion, die ausgeführt und rückgängig gemacht werden kann.
abstract class Command {
  void execute();
  void undo();
}

/// Verwaltet eine Liste von Befehlen für die Undo/Redo-Funktionalität.
class CommandHistory with ChangeNotifier {
  final List<Command> _history = [];
  int _currentIndex = -1;

  /// Gibt an, ob eine Aktion rückgängig gemacht werden kann.
  bool get canUndo => _currentIndex >= 0;

  /// Gibt an, ob eine rückgängig gemachte Aktion wiederholt werden kann.
  bool get canRedo => _currentIndex < _history.length - 1;

  /// Führt einen neuen Befehl aus und fügt ihn zum Verlauf hinzu.
  ///
  /// Wenn neue Befehle ausgeführt werden, wird der "Redo"-Verlauf gelöscht.
  void execute(Command command) {
    // Wenn wir uns in der Mitte des Verlaufs befinden, lösche alles danach.
    if (canRedo) {
      _history.removeRange(_currentIndex + 1, _history.length);
    }
    command.execute();
    _history.add(command);
    _currentIndex++;
    notifyListeners(); // Benachrichtigt Listener (z.B. die UI) über die Zustandsänderung.
  }

  /// Macht den letzten Befehl rückgängig.
  void undo() {
    if (canUndo) {
      _history[_currentIndex].undo();
      _currentIndex--;
      notifyListeners();
    }
  }

  /// Wiederholt den letzten rückgängig gemachten Befehl.
  void redo() {
    if (canRedo) {
      _currentIndex++;
      _history[_currentIndex].execute();
      notifyListeners();
    }
  }

  /// Löscht den gesamten Befehlsverlauf.
  void clear() {
    _history.clear();
    _currentIndex = -1;
    notifyListeners();
  }
}
