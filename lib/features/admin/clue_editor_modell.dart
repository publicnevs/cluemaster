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

    // 1. Mische die neuen Daten in die bestehende JSON-Struktur.
    // An dieser Stelle könnte json['pathSteps'] eine List<PathStep> sein, was den Fehler verursacht.
    json.addAll(riddleData);

    // 2. KORREKTUR: Prüfe explizit den Typ von pathSteps und konvertiere ihn bei Bedarf.
    // Diese Prüfung fängt den Problemfall sicher ab.
    final pathStepsValue = json['pathSteps'];
    if (pathStepsValue is List && pathStepsValue.isNotEmpty && pathStepsValue.first is PathStep) {
        // Es ist eine Liste von Objekten, also wandeln wir sie in eine Liste von Maps um.
        json['pathSteps'] = pathStepsValue.map((step) => (step as PathStep).toJson()).toList();
    }
    
    // 3. Erstelle das neue Clue-Objekt aus der jetzt garantiert korrekten JSON.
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
