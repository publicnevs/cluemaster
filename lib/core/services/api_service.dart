// lib/core/services/api_service.dart

import 'dart:convert';
import 'package:clue_master/data/models/hunt.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

class ApiService {
  // Die öffentliche, funktionierende DDNS-Adresse mit dem externen Port
  static const String _publicBaseUrl = 'https://datenbutler2.synology.me:5002';
  
  // Die private, lokale Adresse für den Zugriff im Heimnetzwerk mit dem internen Host-Port
  static const String _localBaseUrl = 'https://datenbutler2.synology.me:5002';

  /// Wählt automatisch die richtige URL, je nachdem, ob das Gerät im WLAN ist oder nicht.
  Future<String> _getBaseUrl() async {
    final connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.wifi)) {
      // Im WLAN: Direkter, schneller Zugriff über die lokale IP und den internen Host-Port
      debugPrint('[ApiService] Using local base URL: $_localBaseUrl');
      return _localBaseUrl;
    }
    // Außerhalb (z.B. Mobilfunknetz): Zugriff über die öffentliche Internet-Adresse und den externen Router-Port
    debugPrint('[ApiService] Using public base URL: $_publicBaseUrl');
    return _publicBaseUrl;
  }

  /// Ruft die Liste der verfügbaren Missions-Dateinamen vom Server ab.
  Future<List<dynamic>> getMissionList() async {
    final baseUrl = await _getBaseUrl();
    final Uri url = Uri.parse('$baseUrl/api/missions');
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
    final baseUrl = await _getBaseUrl();
    final Uri url = Uri.parse('$baseUrl/api/missions/${Uri.encodeComponent(missionFileName)}');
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

