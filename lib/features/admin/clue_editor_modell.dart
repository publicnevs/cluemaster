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
    final json = _clue.toJson();

    // Pre-process riddleData to ensure pathSteps are in the correct format (List<Map<String, dynamic>>)
    if (riddleData.containsKey('pathSteps') && riddleData['pathSteps'] is List) {
      final List<dynamic> incomingPathSteps = riddleData['pathSteps'];
      if (incomingPathSteps.isNotEmpty && incomingPathSteps.first is PathStep) {
        riddleData['pathSteps'] = incomingPathSteps.map((step) => (step as PathStep).toJson()).toList();
      }
    }

    // Now merge the pre-processed riddleData into the existing JSON structure.
    json.addAll(riddleData);
    
    // The subsequent check for pathStepsValue is still good as a safeguard,
    // but the primary conversion should happen before the addAll.
    final pathStepsValue = json['pathSteps'];
    if (pathStepsValue is List && pathStepsValue.isNotEmpty && pathStepsValue.first is PathStep) {
        json['pathSteps'] = pathStepsValue.map((step) => (step as PathStep).toJson()).toList();
    }
    
    _clue = Clue.fromJson(_clue.code, json);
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
