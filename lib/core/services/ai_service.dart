// lib/core/services/ai_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

// FINALE, KORREKTE IMPORTE
import 'package:saver_gallery/saver_gallery.dart';
import 'package:permission_handler/permission_handler.dart';

import 'api_keys.dart';

/// Service for handling interactions with AI APIs (Gemini, DALL-E).
class AiService {
  static const _uuid = Uuid();

  /// **TEXT-ASSISTENT (Gemini):** Generiert eine komplette Mission basierend auf einem Prompt.
  Future<String?> generateMissionWithAi(String prompt, {String? systemPrompt, String? aiLanguage}) async {
    if (geminiApiKey.isEmpty) {
      throw Exception('Gemini API Key ist nicht in der .env-Datei konfiguriert.');
    }
    
    // UPGRADE: von flash zu pro
    final model = GenerativeModel(model: 'gemini-1.5-pro-latest', apiKey: geminiApiKey);
    final content = <Content>[];
    if (systemPrompt != null) {
      content.add(Content.text(systemPrompt));
    }

    String languageInstruction = '';
    if (aiLanguage != null && aiLanguage.isNotEmpty) {
      languageInstruction = 'Antworte in der Sprache: $aiLanguage. ';
    } else {
      languageInstruction = 'Antworte in der Sprache: Deutsch. ';
    }

    content.add(Content.text(languageInstruction + prompt));
    
    try {
      final response = await model.generateContent(content);
      return response.text;
    } catch (e) {
      debugPrint("❌ Fehler beim Generieren der Mission: $e");
      rethrow;
    }
  }

  /// **TEXT-ANALYST (OpenAI):** Generiert Text (z.B. eine Analyse) basierend auf einem System- und User-Prompt.
  Future<String?> generateTextWithOpenAi(String userPrompt, {required String systemPrompt}) async {
    if (openAiApiKey.isEmpty) {
      throw Exception('OpenAI API Key ist nicht in der .env-Datei konfiguriert.');
    }

    final url = Uri.parse('https://api.openai.com/v1/chat/completions');

    final requestBody = jsonEncode({
      "model": "gpt-4-turbo", // Ein starkes Modell für Analyse-Aufgaben
      "messages": [
        {"role": "system", "content": systemPrompt},
        {"role": "user", "content": userPrompt}
      ],
      "temperature": 0.7, // Etwas kreativ, aber nicht zu zufällig
      "max_tokens": 500,  // Genug Platz für eine ausführliche Antwort
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openAiApiKey',
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(utf8.decode(response.bodyBytes)); // Korrektes UTF-8 Decoding
        return responseBody['choices'][0]['message']['content'];
      } else {
        throw Exception('OpenAI API-Fehler (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      debugPrint("❌ Fehler bei der OpenAI-Textgenerierung: $e");
      rethrow;
    }
  }

  /// **BILD-KÜNSTLER (DALL-E):** Generiert ein Bild, speichert es und gibt die Datei zurück.
  Future<File?> generateAndSaveImage(String prompt, {String? systemPrompt}) async {
    final fullPrompt = systemPrompt != null ? '$systemPrompt\n$prompt' : prompt;
    debugPrint("🤖 Starte DALL-E 3 Bildgenerierung für Prompt: '$fullPrompt'");

    if (openAiApiKey.isEmpty) {
      throw Exception('OpenAI API Key nicht in .env-Datei gefunden.');
    }

    final url = Uri.parse('https://api.openai.com/v1/images/generations');

    final requestBody = jsonEncode({
      "model": "dall-e-3",
      "prompt": fullPrompt,
      "n": 1,
      "size": "1024x1024",
      "quality": "hd",
      "response_format": "b64_json"
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openAiApiKey',
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        final imageBase64 = responseBody['data'][0]['b64_json'];
        final imageBytes = base64Decode(imageBase64);
        
        // 1. Bild temporär für die App speichern (wichtig für die Vorschau im Dialog)
        final dir = await getTemporaryDirectory();
        final fileName = 'ki-bild-${_uuid.v4()}.png';
        final imageFile = File('${dir.path}/$fileName');
        await imageFile.writeAsBytes(imageBytes);
        debugPrint("🖼️ Bild erfolgreich im App-Cache gespeichert: ${imageFile.path}");

        // 2. Kopie in der Handy-Galerie mit dem saver_gallery-Paket speichern
        final hasPermission = await _requestStoragePermission();
        if (hasPermission) {
          await SaverGallery.saveFile(
              file: imageFile.path,
              name: fileName,
              androidRelativePath: "Pictures/MissionControl",
              androidExistNotSave: false);
          debugPrint("🖼️ Kopie des Bildes wurde in der Galerie gespeichert.");
        } else {
          debugPrint("⚠️ Keine Berechtigung zum Speichern in der Galerie.");
        }
        
        // 3. Lokale Datei an den Dialog zurückgeben
        return imageFile;

      } else {
        throw Exception('OpenAI API-Fehler (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      debugPrint("❌ Fehler bei der KI-Bildgenerierung: $e");
      rethrow;
    }
  }
  
  /// Fragt die notwendige Berechtigung zum Speichern von Fotos an.
  Future<bool> _requestStoragePermission() async {
    var status = await Permission.photos.status;
    if (!status.isGranted) {
      status = await Permission.photos.request();
    }
    return status.isGranted;
  }
}