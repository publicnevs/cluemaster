// lib/core/services/ai_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'api_keys.dart';
//
/// Service for handling interactions with AI APIs (Gemini, DALL-E).
class AiService {
  static const _uuid = Uuid();

  /// **TEXT-ASSISTENT (Gemini):** Generiert eine komplette Mission basierend auf einem Prompt.
  Future<String?> generateMissionWithAi(String prompt, {String? systemPrompt, String? aiLanguage}) async {
    if (geminiApiKey.isEmpty) {
      throw Exception('Gemini API Key ist nicht in der .env-Datei konfiguriert.');
    }
    
    final model = GenerativeModel(model: 'gemini-1.5-flash-latest', apiKey: geminiApiKey);
    final content = <Content>[];
    if (systemPrompt != null) {
      content.add(Content.text(systemPrompt));
    }

    String languageInstruction = '';
    if (aiLanguage != null && aiLanguage.isNotEmpty) {
      languageInstruction = 'Antworte in der Sprache: $aiLanguage. ';
    } else {
      languageInstruction = 'Antworte in der Sprache: Deutsch. '; // Default to German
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

  /// **BILD-KÜNSTLER (DALL-E 2):** Generiert ein Bild, speichert es und gibt die Datei zurück.
  Future<File?> generateAndSaveImage(String prompt, {String? systemPrompt}) async {
    final fullPrompt = systemPrompt != null ? '$systemPrompt\n$prompt' : prompt;
    debugPrint("🤖 Starte DALL-E 2 Bildgenerierung für Prompt: '$fullPrompt'");

    if (openAiApiKey.isEmpty) {
      throw Exception('OpenAI API Key nicht in .env-Datei gefunden.');
    }

    final url = Uri.parse('https://api.openai.com/v1/images/generations');

    final requestBody = jsonEncode({
      "model": "dall-e-3",
      "prompt": fullPrompt,
      "n": 1,
      "size": "1024x1024",
      "quality": "hd", // Added quality parameter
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
}//