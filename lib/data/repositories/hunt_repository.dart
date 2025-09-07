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
  static const String _workingCopiesFileName = 'working_copies.json'; // NEU
  static const String _progressHistoryFileName = 'progress_history.json';
  static const String _ongoingProgressFileName = 'ongoing_progress.json';
  

  // *** ÜBERARBEITET: Standard-Items nach Kategorien sortiert ***
  static final List<Item> defaultGlobalItems = [
    // === INTERAKTIVE WERKZEUGE ===
    Item(
      id: 'tool_flashlight',
      name: 'Taschenlampe',
      thumbnailPath: 'ICON:highlight', 
      contentType: ItemContentType.interactive_widget,
      content: 'flashlight',
      description: 'Ein helles LED-Licht, um dunkle Ecken zu erleuchten.',
      itemCategory: ItemCategory.INTERACTIVE,
    ),
    Item(
      id: 'tool_caesar_cipher',
      name: 'Caesar-Chiffre',
      thumbnailPath: 'ICON:password', 
      contentType: ItemContentType.interactive_widget,
      content: 'caesar_cipher',
      description: 'Ein Werkzeug zum Ver- und Entschlüsseln von Caesar-Chiffren.',
      itemCategory: ItemCategory.INTERACTIVE,
    ),
    
    // === NACHSCHLAGEWERKE ===
    Item(
      id: 'info_morse_alphabet',
      name: 'Morse-Alphabet',
      thumbnailPath: 'assets/images/item_crumpled_note.png', 
      contentType: ItemContentType.text,
      content: 'A=.- B=-... C=-.-. D=-.. E=. F=..-. G=--. H=.... I=.. J=.--- K=-.- L=.-.. M=-- N=-. O=--- P=.--. Q=--.- R=.-. S=... T=- U=..- V=...- W=.-- X=-..- Y=-.-- Z=--.. 0=----- 1=.---- 2=..--- 3=...-- 4=....- 5=..... 6=-.... 7=--... 8=---.. 9=----.',
      description: 'Eine Referenztabelle für das internationale Morse-Alphabet.',
      itemCategory: ItemCategory.INFO,
    ),
    
    // === ATMOSPHÄRISCHE GEGENSTÄNDE ===
    Item(
      id: 'item_worn_coin',
      name: 'Abgenutzte Münze',
      thumbnailPath: 'assets/images/item_worn_coin.png',
      contentType: ItemContentType.image,
      content: 'assets/images/item_worn_coin.png',
      description: 'Eine alte, abgenutzte Münze. Auf einer Seite ist ein seltsames Symbol eingraviert.',
      itemCategory: ItemCategory.REGULAR,
    ),
    Item(
      id: 'item_lighter',
      name: 'Antikes Feuerzeug',
      thumbnailPath: 'assets/images/item_lighter.png',
      contentType: ItemContentType.image,
      content: 'assets/images/item_lighter.png',
      description: 'Ein schweres, messingfarbenes Feuerzeug mit gravierten Initialen. Es riecht noch schwach nach Benzin.',
      examineText: 'Die Initialen "R.M." sind auf einer Seite eingraviert. Am Boden steht eine kleine Seriennummer: 1847.',
      itemCategory: ItemCategory.REGULAR,
    ),
  ];

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> _getLocalFile(String fileName) async {
    final path = await _localPath;
    return File('$path/$fileName');
  }

  // --- Lokale Missionen ---

  Future<List<Hunt>> loadHunts() async {
    final file = await _getLocalFile(_huntsFileName);
    try {
      if (!await file.exists()) {
        final assetJson = await rootBundle.loadString('assets/$_huntsFileName');
        await file.writeAsString(assetJson);
      }
      final jsonStr = await file.readAsString();
      final List<dynamic> decodedList = jsonDecode(jsonStr);
      return decodedList.map((json) => Hunt.fromJson(json)).toList();
    } catch (e) {
      debugPrint("⌁ Fehler beim Laden der Mission: $e");
      return [];
    }
  }

  Future<void> saveHunts(List<Hunt> hunts) async {
    final file = await _getLocalFile(_huntsFileName);
    final List<Map<String, dynamic>> jsonList =
        hunts.map((hunt) => hunt.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint("💾 Alle Missionen gespeichert.");
  }

  // --- Arbeitskopien (Working Copies) für Check-out ---

  Future<void> _saveAllWorkingCopies(List<Hunt> copies) async {
    final file = await _getLocalFile(_workingCopiesFileName);
    final jsonList = copies.map((c) => c.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
  }

  Future<List<Hunt>> loadWorkingCopies() async {
    final file = await _getLocalFile(_workingCopiesFileName);
    try {
      if (!await file.exists() || (await file.readAsString()).isEmpty) {
        return [];
      }
      final jsonString = await file.readAsString();
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => Hunt.fromJson(json)).toList();
    } catch (e) {
      debugPrint("Fehler beim Laden der Arbeitskopien: $e");
      return [];
    }
  }

  Future<void> saveWorkingCopy(Hunt hunt) async {
    final allCopies = await loadWorkingCopies();
    final index = allCopies.indexWhere((h) => h.name == hunt.name);
    if (index != -1) {
      allCopies[index] = hunt;
    } else {
      allCopies.add(hunt);
    }
    await _saveAllWorkingCopies(allCopies);
  }

  // KORREKTUR: Rückgabetyp von void zu Future<void> geändert
  Future<void> deleteWorkingCopy(String huntName) async {
    final allCopies = await loadWorkingCopies();
    allCopies.removeWhere((h) => h.name == huntName);
    await _saveAllWorkingCopies(allCopies);
  }
  
  // --- Spielstand & Fortschritt ---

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
    final file = await _getLocalFile(_ongoingProgressFileName);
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
      debugPrint("⌁ Fehler beim Laden der laufenden Spielstände: $e");
      return {};
    }
  }

  Future<void> saveOngoingProgress(Map<String, HuntProgress> allProgress) async {
    final file = await _getLocalFile(_ongoingProgressFileName);
    final Map<String, dynamic> jsonMap = allProgress.map(
      (key, value) => MapEntry(key, value.toJson()),
    );
    await file.writeAsString(jsonEncode(jsonMap));
    debugPrint("💾 Laufende Spielstände gespeichert.");
  }

  Future<void> saveHuntProgressToHistory(HuntProgress progress) async {
    final allProgress = await loadHuntProgressHistory();
    allProgress.add(progress);
    final file = await _getLocalFile(_progressHistoryFileName);
    final List<Map<String, dynamic>> jsonList =
        allProgress.map((p) => p.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint("🏆 Neuer Erfolg für '${progress.huntName}' in der Ruhmeshalle gespeichert.");
  }

  Future<List<HuntProgress>> loadHuntProgressHistory() async {
    final file = await _getLocalFile(_progressHistoryFileName);
    try {
      if (!await file.exists()) return [];
      final jsonStr = await file.readAsString();
      if (jsonStr.isEmpty) return [];
      final List<dynamic> decodedList = jsonDecode(jsonStr);
      return decodedList.map((json) => HuntProgress.fromJson(json)).toList();
    } catch (e) {
      debugPrint("⌁ Fehler beim Laden der Statistik-Historie: $e");
      return [];
    }
  }
}

