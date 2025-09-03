// lib/features/admin/state/clue_editor_model.dart

import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';

class ClueEditorModel extends ChangeNotifier {
  late Clue _clue;
  Clue get clue => _clue;

  // HINWEIS: Der 'isDirty' Status wurde von hier entfernt, um die Performance zu verbessern.
  // Er wird jetzt direkt im Desktop-Editor verwaltet.

  ClueEditorModel initialize(Clue initialClue) {
    _clue = Clue.fromJson(initialClue.code, initialClue.toJson());
    // Der Dirty-Status wird hier nicht mehr zurückgesetzt.
    return this;
  }

  // --- Spezifische Update-Methoden ---

  void updateName(String name) {
    _clue = _clue.copyWith(name: name);
    notifyListeners();
  }

  void updateCode(String code) {
    final oldJson = _clue.toJson();
    _clue = Clue.fromJson(code, oldJson);
    notifyListeners();
  }

  void updateNextClueCode(String? nextClueCode) {
    _clue = _clue.copyWith(nextClueCode: nextClueCode);
    notifyListeners();
  }
  
  void updateLocation({double? latitude, double? longitude}) {
    _clue = _clue.copyWith(latitude: latitude, longitude: longitude);
    notifyListeners();
  }

  void updateRequiredItemId(String? itemId) {
    _clue = _clue.copyWith(requiredItemId: itemId);
    notifyListeners();
  }

  void updateItemInteractions(List<ItemInteraction> interactions) {
    _clue = _clue.copyWith(itemInteractions: interactions);
    notifyListeners();
  }
  
  void updateRewards(List<Reward> rewards) {
    _clue = _clue.copyWith(rewards: rewards);
    notifyListeners();
  }

  void updateItemsToRemove(List<String> itemsToRemove) {
    _clue = _clue.copyWith(itemsToRemove: itemsToRemove);
    notifyListeners();
  }
  
  void updateNotebookEntry(String? entry) {
    _clue = _clue.copyWith(notebookEntry: entry);
    notifyListeners();
  }
  
  void updateNotebookTrigger(NotebookTrigger trigger) {
    _clue = _clue.copyWith(notebookTrigger: trigger);
    notifyListeners();
  }
  
  void updateIsFinalClue(bool isFinal) {
    _clue = _clue.copyWith(isFinalClue: isFinal);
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
    notifyListeners();
  }
}

