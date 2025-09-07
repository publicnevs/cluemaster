// lib/core/services/api_service.dart

import 'dart:convert';
import 'package:clue_master/data/models/hunt.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
// HINWEIS: connectivity_plus wird nicht mehr benötigt und wurde entfernt.

class ApiService {
  // Die App verwendet jetzt immer diese eine Adresse.
  static const String _baseUrl = 'https://datenbutler2.synology.me:5002';

  /// Ruft die Liste der verfügbaren Missions-Dateinamen vom Server ab.
  Future<List<dynamic>> getMissionList() async {
    final Uri url = Uri.parse('$_baseUrl/api/missions');
    debugPrint('[ApiService] Fetching mission list from: $url');

    try {
      // Wir fügen einen Timeout hinzu, damit die App nicht ewig wartet
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      // DEBUG: Gib die rohe Server-Antwort aus
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.body}');

      if (response.statusCode == 200) {
        // WICHTIG: UTF-8 Decoding, um Probleme mit Umlauten zu vermeiden
        final decodedBody = utf8.decode(response.bodyBytes);
        final List<dynamic> data = json.decode(decodedBody);
        return data;
      } else {
        throw Exception('Server-Status ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      // Wir werfen den Fehler weiter, damit der HuntSelectionScreen darauf reagieren kann
      rethrow;
    }
  }

  /// Lädt die Detaildaten einer einzelnen Mission vom Server.
  Future<Hunt> getMissionDetails(String missionFileName) async {
    final Uri url = Uri.parse('$_baseUrl/api/missions/${Uri.encodeComponent(missionFileName)}');
    debugPrint('[ApiService] Fetching mission details from: $url');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 20));
      
      // DEBUG: Gib die rohe Server-Antwort und den Status-Code aus
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.body}');
      debugPrint('[SERVER STATUS for ${url.path}]: ${response.statusCode}');

      if (response.statusCode == 200) {
        // WICHTIG: UTF-8 Decoding ist entscheidend für JSON mit Sonderzeichen
        final decodedBody = utf8.decode(response.bodyBytes);
        return Hunt.fromJson(json.decode(decodedBody));
      } else {
        // Wirf einen detaillierten Fehler, der auch den Body enthält
        throw Exception('Server-Status ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
       debugPrint('[SERVER ERROR for ${url.path}]: $e');
      throw Exception('Laden der Mission fehlgeschlagen. Fehler: $e');
    }
  }
}

