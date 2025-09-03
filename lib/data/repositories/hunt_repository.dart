// lib/data/repositories/hunt_repository.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/models/hunt_progress.dart';
import '../../data/models/hunt.dart';
import '../../data/models/item.dart';

/// Ein Repository zur Verwaltung der Datenpersistenz von Jagden, Fortschritten und Items.
///
/// Diese Klasse ist verantwortlich für das Lesen und Schreiben von Daten aus und in
/// JSON-Dateien im Anwendungsverzeichnis. Sie kapselt die gesamte Logik für den
/// Dateizugriff und die Serialisierung/Deserialisierung von Datenmodellen.
class HuntRepository {
  static const String _huntsFileName = 'hunts.json';
  static const String _progressHistoryFileName = 'progress_history.json';
  static const String _ongoingProgressFileName = 'ongoing_progress.json';
  
  /// Eine Liste von global verfügbaren Standard-Items.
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

  /// Lädt alle verfügbaren Jagden aus dem Speicher.
  ///
  /// Wenn die `hunts.json`-Datei nicht existiert, wird sie aus den Assets
  /// kopiert, um einen anfänglichen Satz von Jagden bereitzustellen.
  /// Gibt eine Liste von [Hunt]-Objekten zurück.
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
      debugPrint("⌁ Fehler beim Laden der Mission: $e");
      return [];
    }
  }

  /// Speichert eine Liste von [Hunt]-Objekten in der `hunts.json`-Datei.
  ///
  /// - [hunts]: Die Liste der zu speichernden Jagden.
  Future<void> saveHunts(List<Hunt> hunts) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_huntsFileName');
    final List<Map<String, dynamic>> jsonList =
        hunts.map((hunt) => hunt.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint("💾 Alle Missionen gespeichert.");
  }

  /// Setzt den Fortschritt für eine bestimmte Jagd zurück.
  ///
  /// Setzt `solved` und `hasBeenViewed` für alle Hinweise und `hasBeenTriggered`
  /// für alle Geofence-Auslöser zurück.
  ///
  /// - [hunt]: Die Jagd, deren Fortschritt zurückgesetzt werden soll.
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
  
  /// Lädt die Fortschrittsdaten aller laufenden Jagden.
  ///
  /// Gibt eine Map zurück, bei der der Schlüssel der Jagdname und der Wert
  /// das [HuntProgress]-Objekt ist.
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
      debugPrint("⌁ Fehler beim Laden der laufenden Spielstände: $e");
      return {};
    }
  }

  /// Speichert die Fortschrittsdaten aller laufenden Jagden.
  ///
  /// - [allProgress]: Eine Map mit den zu speichernden Fortschrittsdaten.
  Future<void> saveOngoingProgress(Map<String, HuntProgress> allProgress) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_ongoingProgressFileName');
    final Map<String, dynamic> jsonMap = allProgress.map(
      (key, value) => MapEntry(key, value.toJson()),
    );
    await file.writeAsString(jsonEncode(jsonMap));
    debugPrint("💾 Laufende Spielstände gespeichert.");
  }

  /// Speichert den Fortschritt einer abgeschlossenen Jagd in der Historie.
  ///
  /// - [progress]: Das [HuntProgress]-Objekt der abgeschlossenen Jagd.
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

  /// Lädt die Historie aller abgeschlossenen Jagden.
  ///
  /// Gibt eine Liste von [HuntProgress]-Objekten zurück.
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
      debugPrint("⌁ Fehler beim Laden der Statistik-Historie: $e");
      return [];
    }
  }
}