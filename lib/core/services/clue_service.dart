// lib/core/services/clue_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:archive/archive_io.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/hunt_progress.dart';
import 'api_keys.dart'; // WICHTIG: Nutzt jetzt die neue, sichere api_keys.dart
import '../../data/models/hunt.dart';
import '../../data/models/clue.dart';
import '../../data/models/item.dart';

class ClueService {
  static const String _huntsFileName = 'hunts.json';
  static const String _settingsFileName = 'admin_settings.json';
  static const String _progressHistoryFileName = 'progress_history.json';
  static const String _ongoingProgressFileName = 'ongoing_progress.json';
  static const String _globalItemsFileName = 'global_items.json';
  static const _uuid = Uuid();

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
  // --- Methoden für Import & Export ---
  
  Future<void> exportHunt(Hunt hunt, BuildContext context) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final archive = Archive();
      final mediaFilesToPack = <File>{};

      final exportHunt = Hunt.fromJson(hunt.toJson());
      final Map<String, Clue> updatedClues = {};

      for (var entry in exportHunt.clues.entries) {
        final clue = entry.value;
        String newContent = clue.content;

        if (clue.content.startsWith('file://')) {
          final file = File(clue.content.replaceFirst('file://', ''));
          if (await file.exists()) {
            mediaFilesToPack.add(file);
            newContent = 'media/${file.path.split('/').last}';
          } else {
            debugPrint("⚠️ Datei nicht gefunden, wird ignoriert: ${file.path}");
          }
        }
        
        final clueJson = clue.toJson();
        clueJson['content'] = newContent;
        clueJson['solved'] = false;
        clueJson['hasBeenViewed'] = false;
        updatedClues[entry.key] = Clue.fromJson(entry.key, clueJson);
      }
      exportHunt.clues = updatedClues;

      for (var file in mediaFilesToPack) {
        final bytes = await file.readAsBytes();
        archive.addFile(
            ArchiveFile('media/${file.path.split('/').last}', bytes.length, bytes));
      }

      final huntJsonString = jsonEncode(exportHunt.toJson());
      archive.addFile(
          ArchiveFile('hunt.json', huntJsonString.length, utf8.encode(huntJsonString)));

      final zipEncoder = ZipEncoder();
      final zipData = zipEncoder.encode(archive);
      if (zipData == null) {
        throw Exception("Fehler beim Erstellen der ZIP-Datei.");
      }

      final sanitizedHuntName = hunt.name.replaceAll(RegExp(r'[\\/*?:"<>|]'), '_');
      final exportFile = File('${tempDir.path}/$sanitizedHuntName.cluemaster');
      await exportFile.writeAsBytes(zipData);

      final box = context.findRenderObject() as RenderBox?;
      if (box != null) {
        await Share.shareXFiles(
          [XFile(exportFile.path)],
          text: 'Hier ist die Mission "${hunt.name}"!',
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        );
      } else {
        await Share.shareXFiles(
          [XFile(exportFile.path)],
          text: 'Hier ist die Mission "${hunt.name}"!',
        );
      }
    } catch (e) {
      debugPrint("❌ Fehler beim Exportieren der Jagd: $e");
      rethrow;
    }
  }

  Future<String?> importHunt() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result == null || result.files.single.path == null) {
      return null;
    }

    try {
      final importFile = File(result.files.single.path!);
      
      if (!importFile.path.toLowerCase().endsWith('.cluemaster')) {
          throw Exception("Die ausgewählte Datei ist keine .cluemaster-Datei.");
      }

      final bytes = await importFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      final huntJsonFile = archive.findFile('hunt.json');
      if (huntJsonFile == null) throw Exception("Datei 'hunt.json' nicht im Archiv gefunden.");
      
      final huntJsonString = utf8.decode(huntJsonFile.content as List<int>);
      final importedHuntData = jsonDecode(huntJsonString);
      Hunt huntToSave = Hunt.fromJson(importedHuntData);

      final appDir = await getApplicationDocumentsDirectory();
      for (var file in archive.files) {
        if (file.name.startsWith('media/')) {
          final mediaFile = File('${appDir.path}/${file.name}');
          await mediaFile.create(recursive: true);
          await mediaFile.writeAsBytes(file.content as List<int>);
        }
      }

      final Map<String, Clue> updatedClues = {};
      for (var entry in huntToSave.clues.entries) {
        final clue = entry.value;
        String newContent = clue.content;
        if (clue.content.startsWith('media/')) {
          newContent = 'file://${appDir.path}/${clue.content}';
        }
        final clueJson = clue.toJson();
        clueJson['content'] = newContent;
        updatedClues[entry.key] = Clue.fromJson(entry.key, clueJson);
      }
      huntToSave.clues = updatedClues;

      final allHunts = await loadHunts();
      
      if (allHunts.any((h) => h.name.toLowerCase() == huntToSave.name.toLowerCase())) {
        String originalName = huntToSave.name;
        int counter = 1;
        String newName;
        do {
          newName = '$originalName ($counter)';
          counter++;
        } while (allHunts.any((h) => h.name.toLowerCase() == newName.toLowerCase()));
        
        huntToSave = Hunt(
          name: newName,
          clues: huntToSave.clues,
          briefingText: huntToSave.briefingText,
          briefingImageUrl: huntToSave.briefingImageUrl,
          targetTimeInMinutes: huntToSave.targetTimeInMinutes,
          items: huntToSave.items,
          startingItemIds: huntToSave.startingItemIds,
          geofenceTriggers: huntToSave.geofenceTriggers,
          primaryColorHex: huntToSave.primaryColorHex,
          fontFamily: huntToSave.fontFamily,
          clueOrder: huntToSave.clueOrder,
        );
      }

      allHunts.add(huntToSave);
      await saveHunts(allHunts);
      
      return huntToSave.name;
    } catch (e) {
      debugPrint("❌ Fehler beim Importieren der Jagd: $e");
      return "ERROR";
    }
  }

  // --- Methoden für Admin-Passwort ---

  Future<String> loadAdminPassword() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$_settingsFileName');
      if (await file.exists()) {
        final jsonStr = await file.readAsString();
        final Map<String, dynamic> settings = jsonDecode(jsonStr);
        return settings['admin_password'] ?? 'admin123';
      } else {
        return 'admin123';
      }
    } catch (e) {
      debugPrint("❌ Fehler beim Laden des Admin-Passworts: $e");
      return 'admin123';
    }
  }

  Future<void> saveAdminPassword(String password) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_settingsFileName');
    final settings = {'admin_password': password};
    await file.writeAsString(jsonEncode(settings));
    debugPrint("🔑 Admin-Passwort aktualisiert.");
  }
  
  /// **TEXT-ASSISTENT:** Generiert eine komplette Mission basierend auf einem Prompt.
  Future<String?> generateMissionWithAi(String prompt) async {
    // *** ÄNDERUNG START ***
    if (geminiApiKey.isEmpty) { // Vereinfachte Prüfung
      throw Exception('Gemini API Key ist nicht in der .env-Datei konfiguriert.');
    }
    // *** ÄNDERUNG ENDE ***
    
    final model = GenerativeModel(model: 'gemini-1.5-flash-latest', apiKey: geminiApiKey);
    final content = [Content.text(prompt)];
    
    try {
      final response = await model.generateContent(content);
      return response.text;
    } catch (e) {
      debugPrint("❌ Fehler beim Generieren der Mission: $e");
      rethrow;
    }
  }

  /// **BILD-KÜNSTLER (DALL-E 2):** Generiert ein Bild, speichert es und gibt die Datei zurück.
  Future<File?> generateAndSaveImage(String prompt) async {
    debugPrint("🤖 Starte DALL-E 2 Bildgenerierung für Prompt: '$prompt'");

    // *** ÄNDERUNG START ***
    // Liest den Schlüssel jetzt aus der zentralen, sicheren api_keys.dart
    if (openAiApiKey.isEmpty) {
      throw Exception('OpenAI API Key nicht in .env-Datei gefunden.');
    }
    // *** ÄNDERUNG ENDE ***

    final url = Uri.parse('https://api.openai.com/v1/images/generations');

    final requestBody = jsonEncode({
      "model": "dall-e-2", // Günstigstes Modell
      "prompt": prompt,
      "n": 1,
      "size": "1024x1024", // Standard-Qualität
      "response_format": "b64_json"
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openAiApiKey', // Verwendet die neue Variable
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        
        final imageBase64 = responseBody['data'][0]['b64_json'];
        final imageBytes = base64Decode(imageBase64);
        
        final dir = await getApplicationDocumentsDirectory();
        final fileName = 'ki-bild-${_uuid.v4()}.png';
        final imageFile = File('${dir.path}/$fileName');
        await imageFile.writeAsBytes(imageBytes);
        
        debugPrint("🖼️ DALL-E 2-Bild erfolgreich gespeichert unter: ${imageFile.path}");
        return imageFile;

      } else {
        throw Exception('OpenAI API-Fehler (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      debugPrint("❌ Fehler bei der KI-Bildgenerierung: $e");
      rethrow;
    }
  }
}