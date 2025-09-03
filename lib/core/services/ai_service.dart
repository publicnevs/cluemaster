// lib/core/services/ai_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package.uuid/uuid.dart';

import 'package:saver_gallery/saver_gallery.dart';
import 'package:permission_handler/permission_handler.dart';

import 'api_keys.dart';

/// Ein Service, der die Interaktion mit verschiedenen KI-APIs (Gemini, DALL-E) kapselt.
///
/// Diese Klasse bietet Methoden zur Generierung von textbasierten Inhalten und Bildern
/// und kümmert sich um die Kommunikation mit den entsprechenden Endpunkten,
/// die Fehlerbehandlung und das Speichern der Ergebnisse.
class AiService {
  static const _uuid = Uuid();

  /// Generiert textbasierte Inhalte mit der Google Gemini API.
  ///
  /// Diese Methode sendet einen [prompt] und einen optionalen [systemPrompt]
  /// an das Gemini-Modell und gibt die generierte Textantwort zurück.
  ///
  /// - [prompt]: Die Hauptanweisung oder Frage an das KI-Modell.
  /// - [systemPrompt]: Ein optionaler Kontext oder eine Anweisung, die das
  ///   Verhalten der KI für die Anfrage steuert.
  /// - [aiLanguage]: Die Zielsprache für die Antwort der KI.
  ///
  /// Wirft eine [Exception], wenn der Gemini API-Schlüssel nicht konfiguriert ist.
  /// Gibt bei einem Fehler `null` zurück und loggt die Ausnahme.
  Future<String?> generateMissionWithAi(String prompt,
      {String? systemPrompt, String? aiLanguage}) async {
    if (geminiApiKey.isEmpty) {
      throw Exception(
          'Gemini API Key ist nicht in der .env-Datei konfiguriert.');
    }

    final model =
        GenerativeModel(model: 'gemini-1.5-pro-latest', apiKey: geminiApiKey);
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

  /// Generiert ein Bild mit der DALL-E 3 API, speichert es lokal und in der Galerie.
  ///
  /// - [prompt]: Die textuelle Beschreibung des zu generierenden Bildes.
  /// - [systemPrompt]: Optionaler Kontext, der dem Prompt vorangestellt wird,
  ///   um den Stil oder Inhalt des Bildes weiter zu beeinflussen.
  ///
  /// Gibt ein [File]-Objekt zurück, das auf das temporär gespeicherte Bild verweist.
  /// Wirft eine [Exception] bei API-Fehlern oder wenn der OpenAI API-Schlüssel fehlt.
  Future<File?> generateAndSaveImage(String prompt,
      {String? systemPrompt}) async {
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
        debugPrint(
            "🖼️ Bild erfolgreich im App-Cache gespeichert: ${imageFile.path}");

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
        throw Exception(
            'OpenAI API-Fehler (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      debugPrint("❌ Fehler bei der KI-Bildgenerierung: $e");
      rethrow;
    }
  }

  /// Fordert die Berechtigung zum Speichern von Fotos im Gerätespeicher an.
  ///
  /// Verwendet das `permission_handler`-Paket, um den Status der Fotoberechtigung
  /// zu prüfen und bei Bedarf anzufordern.
  ///
  /// Gibt `true` zurück, wenn die Berechtigung erteilt wurde, andernfalls `false`.
  Future<bool> _requestStoragePermission() async {
    var status = await Permission.photos.status;
    if (!status.isGranted) {
      status = await Permission.photos.request();
    }
    return status.isGranted;
  }
}