// lib/features/admin/state/clue_editor_model.dart

import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';

class ClueEditorModel extends ChangeNotifier {
  late Clue _clue;
  Clue get clue => _clue;
  
  // HINZUGEFÜGT: Flag für ungespeicherte Änderungen
  bool _isDirty = false;
  bool get isDirty => _isDirty;

  ClueEditorModel initialize(Clue initialClue) {
    _clue = Clue.fromJson(initialClue.code, initialClue.toJson());
    _isDirty = false; // Zurücksetzen bei Initialisierung
    notifyListeners();
    return this;
  }
  
  // HINZUGEFÜGT: Methode, um den Status nach dem Speichern zurückzusetzen
  void markAsClean() {
    _isDirty = false;
    notifyListeners();
  }

  // --- Spezifische Update-Methoden ---
  // Jede Methode, die Daten ändert, setzt jetzt das _isDirty-Flag.

  void updateName(String name) {
    _clue = _clue.copyWith(name: name);
    _isDirty = true;
    notifyListeners();
  }

  void updateCode(String code) {
    final oldJson = _clue.toJson();
    _clue = Clue.fromJson(code, oldJson);
    _isDirty = true;
    notifyListeners();
  }

  void updateNextClueCode(String? nextClueCode) {
    _clue = _clue.copyWith(nextClueCode: nextClueCode);
    _isDirty = true;
    notifyListeners();
  }
  
  void updateLocation({double? latitude, double? longitude}) {
    _clue = _clue.copyWith(latitude: latitude, longitude: longitude);
    _isDirty = true;
    notifyListeners();
  }

  void updateRequiredItemId(String? itemId) {
    _clue = _clue.copyWith(requiredItemId: itemId);
    _isDirty = true;
    notifyListeners();
  }

  void updateItemInteractions(List<ItemInteraction> interactions) {
    _clue = _clue.copyWith(itemInteractions: interactions);
    _isDirty = true;
    notifyListeners();
  }
  
  void updateRewards(List<Reward> rewards) {
    _clue = _clue.copyWith(rewards: rewards);
    _isDirty = true;
    notifyListeners();
  }

  void updateItemsToRemove(List<String> itemsToRemove) {
    _clue = _clue.copyWith(itemsToRemove: itemsToRemove);
    _isDirty = true;
    notifyListeners();
  }
  
  void updateNotebookEntry(String? entry) {
    _clue = _clue.copyWith(notebookEntry: entry);
    _isDirty = true;
    notifyListeners();
  }
  
  void updateNotebookTrigger(NotebookTrigger trigger) {
    _clue = _clue.copyWith(notebookTrigger: trigger);
    _isDirty = true;
    notifyListeners();
  }
  
  void updateIsFinalClue(bool isFinal) {
    _clue = _clue.copyWith(isFinalClue: isFinal);
    _isDirty = true;
    notifyListeners();
  }

  void updateContent({
    String? type,
    String? content,
    String? description,
    ImageEffect? imageEffect,
    TextEffect? textEffect,
    bool? autostartMedia,
    MediaOptions? mediaOptions,
    String? taskDescription,
    ShareOptions? shareOptions,
    MagicalScanner? magicalScanner,
    String? audioContentPath,
    bool? audioLoop,
    double? audioVolume,
    bool? disableAppSounds
  }) {
    _clue = _clue.copyWith(
      type: type,
      content: content,
      description: description,
      imageEffect: imageEffect,
      textEffect: textEffect,
      autostartMedia: autostartMedia,
      mediaOptions: mediaOptions,
      taskDescription: taskDescription,
      shareOptions: shareOptions,
      magicalScanner: magicalScanner,
      audioContentPath: audioContentPath,
      audioLoop: audioLoop,
      audioVolume: audioVolume,
      disableAppSounds: disableAppSounds,
    );
    _isDirty = true;
    notifyListeners();
  }
  
  void updateRiddleData(Map<String, dynamic> riddleData) {
    final json = _clue.toJson();
    riddleData.forEach((key, value) {
       if (value is Enum) {
        json[key] = value.toString();
      } else {
        json[key] = value;
      }
    });
    _clue = Clue.fromJson(_clue.code, json);

    if (riddleData.containsKey('riddleType') && riddleData['riddleType'] == RiddleType.none) {
      _clue = _clue.copyWith(
        question: null,
        answer: null,
        options: null,
        help: const Help(),
        pathSteps: [],
        decisionNextClueCodes: [],
        decisionTransitions: List.filled(4, TransitionType.animatedInput),
      );
    }
    _isDirty = true;
    notifyListeners();
  }

  void updateHelpTexts({String? hint1, String? hint2, String? solution}) {
    _clue = _clue.copyWith(
      help: _clue.help.copyWith(
        hint1: hint1,
        hint2: hint2,
        solution: solution,
      ),
    );
    _isDirty = true;
    notifyListeners();
  }
}
