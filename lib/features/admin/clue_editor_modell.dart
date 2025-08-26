// lib/features/admin/state/clue_editor_model.dart

import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';

class ClueEditorModel extends ChangeNotifier {
  // Das ist unser zentrales Datenobjekt. Es ist privat.
  late Clue _clue;

  // Ein öffentlicher Getter, damit die UI die Daten lesen kann.
  Clue get clue => _clue;

  // Initialisiert das Modell mit den Startdaten.
  void initialize(Clue initialClue) {
    // Erstellt eine tiefe Kopie, um das Original nicht zu verändern
    _clue = Clue.fromJson(initialClue.code, initialClue.toJson());
  }

  // --- Methoden zum Aktualisieren der Daten ---

  void updateName(String name) {
    final json = _clue.toJson();
    json['name'] = name;
    _clue = Clue.fromJson(_clue.code, json);
    notifyListeners();
  }

  void updateCode(String code) {
    final oldJson = _clue.toJson();
    _clue = Clue.fromJson(code, oldJson);
    notifyListeners();
  }

  void updateRequiredItemId(String? itemId) {
    final json = _clue.toJson();
    json['requiredItemId'] = itemId;
    _clue = Clue.fromJson(_clue.code, json);
    notifyListeners();
  }
  
  void updateContent({String? type, String? content, String? description, ImageEffect? imageEffect, TextEffect? textEffect, bool? autostartMedia}) {
    final json = _clue.toJson();
    if (type != null) json['type'] = type;
    if (content != null) json['content'] = content;
    if (description != null) json['description'] = description;
    if (imageEffect != null) json['imageEffect'] = imageEffect.toString();
    if (textEffect != null) json['textEffect'] = textEffect.toString();
    if (autostartMedia != null) json['autostartMedia'] = autostartMedia;
    _clue = Clue.fromJson(_clue.code, json);
    notifyListeners();
  }
  
  void updateRiddleData(Map<String, dynamic> riddleData) {
    final currentClueJson = _clue.toJson(); // Get current state as JSON

    // Create a mutable copy of the JSON to modify
    final Map<String, dynamic> newClueJson = Map.from(currentClueJson);

    // Handle pathSteps specifically from riddleData
    if (riddleData.containsKey('pathSteps')) {
      final List<dynamic> incomingPathSteps = riddleData['pathSteps'];
      if (incomingPathSteps is List) {
        // Convert all PathStep objects to their JSON representation
        newClueJson['pathSteps'] = incomingPathSteps.map((item) {
          if (item is PathStep) {
            return item.toJson();
          }
          return item; // Assume it's already a Map<String, dynamic> or other valid type
        }).toList();
      } else {
        // If pathSteps is not a list, just assign it directly (e.g., null)
        newClueJson['pathSteps'] = incomingPathSteps;
      }
      // Remove pathSteps from riddleData so it's not merged again by addAll
      riddleData.remove('pathSteps');
    }

    // Merge the rest of the riddleData (excluding pathSteps, which are already handled)
    newClueJson.addAll(riddleData);

    // Ensure any remaining PathStep objects (e.g., if they came from currentClueJson and weren't overwritten)
    // are also converted before creating the new Clue object. This is a final safeguard.
    final finalPathStepsValue = newClueJson['pathSteps'];
    if (finalPathStepsValue is List) {
      newClueJson['pathSteps'] = finalPathStepsValue.map((item) {
        if (item is PathStep) {
          return item.toJson();
        }
        return item;
      }).toList();
    }

    _clue = Clue.fromJson(_clue.code, newClueJson);
    notifyListeners();
  }

  void updateLogicData(Map<String, dynamic> logicData) {
    final json = _clue.toJson();
    logicData.forEach((key, value) {
      json[key] = value;
    });
    _clue = Clue.fromJson(_clue.code, json);
    notifyListeners();
  }
  
  void updateItemInteractions(List<ItemInteraction> interactions) {
    final json = _clue.toJson();
    json['itemInteractions'] = interactions.map((i) => i.toJson()).toList();
    _clue = Clue.fromJson(_clue.code, json);
    notifyListeners();
  }
}
