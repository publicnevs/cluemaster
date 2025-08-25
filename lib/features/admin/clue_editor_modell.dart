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
    _clue = Clue.fromJson(initialClue.code, initialClue.toJson());
  }

  // --- Methoden zum Aktualisieren der Daten ---
  // Jede Methode ändert eine Eigenschaft und ruft dann notifyListeners() auf,
  // um die UI über die Änderung zu informieren.

  void updateName(String name) {
    _clue = Clue.fromJson(clue.code, clue.toJson()..['name'] = name);
    notifyListeners();
  }

  void updateCode(String code) {
    // Der Code ist der Schlüssel, daher müssen wir das Objekt neu erstellen.
    final oldJson = clue.toJson();
    _clue = Clue.fromJson(code, oldJson);
    notifyListeners();
  }

  void updateRequiredItemId(String? itemId) {
    _clue = Clue.fromJson(clue.code, clue.toJson()..['requiredItemId'] = itemId);
    notifyListeners();
  }
  
  void updateContent(String type, String content, String description, ImageEffect iEffect, TextEffect tEffect) {
    final json = clue.toJson();
    json['type'] = type;
    json['content'] = content;
    json['description'] = description;
    json['imageEffect'] = iEffect.toString();
    json['textEffect'] = tEffect.toString();
    _clue = Clue.fromJson(clue.code, json);
    notifyListeners();
  }
  
  void updateRiddleData(Map<String, dynamic> riddleData) {
    final json = clue.toJson();
    // Alle Schlüssel aus den Rätseldaten in die Haupt-JSON mergen
    riddleData.forEach((key, value) {
      json[key] = value;
    });
    _clue = Clue.fromJson(clue.code, json);
    notifyListeners();
  }

  void updateLogicData(Map<String, dynamic> logicData) {
    final json = clue.toJson();
    logicData.forEach((key, value) {
      json[key] = value;
    });
    _clue = Clue.fromJson(clue.code, json);
    notifyListeners();
  }
  
  void updateItemInteractions(List<ItemInteraction> interactions) {
    final json = clue.toJson();
    json['itemInteractions'] = interactions.map((i) => i.toJson()).toList();
    _clue = Clue.fromJson(clue.code, json);
    notifyListeners();
  }
}