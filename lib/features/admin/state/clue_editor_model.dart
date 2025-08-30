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
  // Jede Methode ändert eine Eigenschaft und ruft dann notifyListeners() auf,
  // um die UI über die Änderung zu informieren.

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
  
  void updateContent({String? type, String? content, String? description, ImageEffect? imageEffect, TextEffect? textEffect, bool? autostartMedia, MediaOptions? mediaOptions, String? taskDescription, ShareOptions? shareOptions, MagicalScanner? magicalScanner, String? audioContentPath, bool? audioLoop, double? audioVolume, bool? disableAppSounds}) {
    final json = _clue.toJson();
    if (type != null) json['type'] = type;
    if (content != null) json['content'] = content;
    if (description != null) json['description'] = description;
    if (imageEffect != null) json['imageEffect'] = imageEffect.toString();
    if (textEffect != null) json['textEffect'] = textEffect.toString();
    if (autostartMedia != null) json['autostartMedia'] = autostartMedia;
    if (mediaOptions != null) json['mediaOptions'] = mediaOptions.toJson();
    if (taskDescription != null) json['taskDescription'] = taskDescription;
    if (shareOptions != null) json['shareOptions'] = shareOptions.toJson();
    if (magicalScanner != null) json['magicalScanner'] = magicalScanner.toJson();
    if (audioContentPath != null) json['audioContentPath'] = audioContentPath;
    if (audioLoop != null) json['audioLoop'] = audioLoop;
    if (audioVolume != null) json['audioVolume'] = audioVolume;
    if (disableAppSounds != null) json['disableAppSounds'] = disableAppSounds;
    _clue = Clue.fromJson(_clue.code, json);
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
    debugPrint('ClueEditorModel: updateRiddleData called. New clue latitude: ${_clue.latitude}, longitude: ${_clue.longitude}');
    notifyListeners();
  }

  void updateLogicData(Map<String, dynamic> logicData) {
    final json = _clue.toJson();
    logicData.forEach((key, value) {
      if (key == 'rewards' && value is List<Reward>) {
        json[key] = value.map((r) => r.toJson()).toList();
      } else if (value is Enum) { // ADDED THIS CONDITION
        json[key] = value.toString(); // Convert enum to string
      } else {
        json[key] = value;
      }
    });
    _clue = Clue.fromJson(_clue.code, json);
    debugPrint('ClueEditorModel: updateLogicData called. New rewards: ${_clue.rewards.map((r) => r.itemId).join(', ')}');
    notifyListeners();
  }
  
  void updateItemInteractions(List<ItemInteraction> interactions) {
    final json = _clue.toJson();
    json['itemInteractions'] = interactions.map((i) => i.toJson()).toList();
    _clue = Clue.fromJson(_clue.code, json);
    notifyListeners();
  }
}