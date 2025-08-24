// lib/data/repositories/hunt_repository.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/models/hunt_progress.dart';
import '../../data/models/hunt.dart';
import '../../data/models/item.dart';

/// Repository for handling data persistence of hunts, progress, and items.
class HuntRepository {
  static const String _huntsFileName = 'hunts.json';
  static const String _progressHistoryFileName = 'progress_history.json';
  static const String _ongoingProgressFileName = 'ongoing_progress.json';
  static const String _globalItemsFileName = 'global_items.json';

  static final List<Item> _defaultGlobalItems = [
    Item(
      id: 'tool_flashlight',
      name: 'Taschenlampe',
      thumbnailPath: 'assets/items/placeholder.png',
      contentType: ItemContentType.interactive_widget,
      content: 'flashlight',
      description: 'Ein helles LED-Licht, um dunkle Ecken zu erleuchten.',
      itemCategory: ItemCategory.INTERACTIVE,
    ),
    Item(
      id: 'tool_caesar_cipher',
      name: 'Caesar-Chiffre',
      thumbnailPath: 'assets/items/placeholder.png',
      contentType: ItemContentType.interactive_widget,
      content: 'caesar_cipher',
      description: 'Ein Werkzeug zum Ver- und Entschlüsseln von Caesar-Chiffren.',
      itemCategory: ItemCategory.INTERACTIVE,
    ),
    Item(
      id: 'info_morse_alphabet',
      name: 'Morse-Alphabet',
      thumbnailPath: 'assets/items/placeholder.png',
      contentType: ItemContentType.text,
      content: 'A=.- B=-... C=-.-. ...',
      description: 'Eine Referenztabelle für das internationale Morse-Alphabet.',
      itemCategory: ItemCategory.INFO,
    ),
  ];

  Future<List<Hunt>> loadHunts() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_huntsFileName');
    try {
      if (!await file.exists()) {
        final assetJson = await rootBundle.loadString('assets/$_huntsFileName');
        await file.writeAsString(assetJson);
      }
      final jsonStr = await file.readAsString();
      final List<dynamic> decodedList = jsonDecode(jsonStr);
      return decodedList.map((json) => Hunt.fromJson(json)).toList();
    } catch (e) {
      debugPrint("❌ Fehler beim Laden der Mission: $e");
      return [];
    }
  }

  Future<void> saveHunts(List<Hunt> hunts) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_huntsFileName');
    final List<Map<String, dynamic>> jsonList =
        hunts.map((hunt) => hunt.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint("💾 Alle Missionen gespeichert.");
  }

  Future<void> resetHuntProgress(Hunt hunt) async {
    final allHunts = await loadHunts();
    final huntIndex = allHunts.indexWhere((h) => h.name == hunt.name);

    if (huntIndex != -1) {
      allHunts[huntIndex].clues.forEach((code, clue) {
        clue.solved = false;
        clue.hasBeenViewed = false;
        clue.viewedTimestamp = null;
      });
      for (var trigger in allHunts[huntIndex].geofenceTriggers) {
        trigger.hasBeenTriggered = false;
      }
      await saveHunts(allHunts);
      debugPrint("🔄 Fortschritt für '${hunt.name}' zurückgesetzt.");
    }
  }
  
  Future<Map<String, HuntProgress>> loadOngoingProgress() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_ongoingProgressFileName');
    try {
      if (!await file.exists() || await file.readAsString() == '') {
        return {};
      }
      final jsonStr = await file.readAsString();
      final Map<String, dynamic> decodedMap = jsonDecode(jsonStr);
      return decodedMap.map(
        (key, value) => MapEntry(key, HuntProgress.fromJson(value)),
      );
    } catch (e) {
      debugPrint("❌ Fehler beim Laden der laufenden Spielstände: $e");
      return {};
    }
  }

  Future<void> saveOngoingProgress(Map<String, HuntProgress> allProgress) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_ongoingProgressFileName');
    final Map<String, dynamic> jsonMap = allProgress.map(
      (key, value) => MapEntry(key, value.toJson()),
    );
    await file.writeAsString(jsonEncode(jsonMap));
    debugPrint("💾 Laufende Spielstände gespeichert.");
  }

  Future<void> saveHuntProgressToHistory(HuntProgress progress) async {
    final allProgress = await loadHuntProgressHistory();
    allProgress.add(progress);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_progressHistoryFileName');
    final List<Map<String, dynamic>> jsonList =
        allProgress.map((p) => p.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint("🏆 Neuer Erfolg für '${progress.huntName}' in der Ruhmeshalle gespeichert.");
  }

  Future<List<HuntProgress>> loadHuntProgressHistory() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_progressHistoryFileName');
    try {
      if (!await file.exists()) return [];
      final jsonStr = await file.readAsString();
      if (jsonStr.isEmpty) return [];
      final List<dynamic> decodedList = jsonDecode(jsonStr);
      return decodedList.map((json) => HuntProgress.fromJson(json)).toList();
    } catch (e) {
      debugPrint("❌ Fehler beim Laden der Statistik-Historie: $e");
      return [];
    }
  }

  Future<List<Item>> loadGlobalItems() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_globalItemsFileName');
    List<Item> items = [];
    try {
      if (await file.exists()) {
        final jsonStr = await file.readAsString();
        if (jsonStr.isNotEmpty) {
          final List<dynamic> decodedList = jsonDecode(jsonStr);
          items = decodedList.map((json) => Item.fromJson(json)).toList();
        }
      }
      
      bool wasModified = await _ensureDefaultGlobalItems(items);
      if (wasModified) {
        await saveGlobalItems(items);
      }

      return items;
    } catch (e) {
      debugPrint("❌ Fehler beim Laden der globalen Items: $e");
      return [];
    }
  }

  Future<void> saveGlobalItems(List<Item> items) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_globalItemsFileName');
    final List<Map<String, dynamic>> jsonList =
        items.map((item) => item.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint("💾 Globale Werkzeugkiste gespeichert.");
  }

  Future<bool> _ensureDefaultGlobalItems(List<Item> existingItems) async {
    bool modified = false;
    final existingIds = existingItems.map((item) => item.id).toSet();

    for (final defaultItem in _defaultGlobalItems) {
      if (!existingIds.contains(defaultItem.id)) {
        existingItems.add(defaultItem);
        modified = true;
        debugPrint("🔧 Standard-Werkzeug '${defaultItem.name}' wurde zur globalen Liste hinzugefügt.");
      }
    }
    return modified;
  }
}