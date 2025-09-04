// lib/core/services/api_service.dart

import 'dart:convert';
import 'package:clue_master/data/models/hunt.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

class ApiService {
  // Die öffentliche, funktionierende DDNS-Adresse
  static const String _publicBaseUrl = 'https://datenbutler2.synology.me:5002';
  
  // Die private, lokale Adresse für den Zugriff im Heimnetzwerk
  static const String _localBaseUrl = 'http://192.168.178.21:5003';

  /// Wählt automatisch die richtige URL, je nachdem, ob das Gerät im WLAN ist oder nicht.
  Future<String> _getBaseUrl() async {
    final connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.wifi)) {
      // Im WLAN: Direkter, schneller Zugriff über die lokale IP
      return _localBaseUrl;
    }
    // Außerhalb (z.B. Mobilfunknetz): Zugriff über die öffentliche Internet-Adresse
    return _publicBaseUrl;
  }

  /// Ruft die Liste der verfügbaren Missions-Dateinamen vom Server ab.
  Future<List<Map<String, dynamic>>> getMissionList() async {
    final baseUrl = await _getBaseUrl();
    // Dies ist die korrekte, öffentliche API-Route
    final Uri url = Uri.parse('$baseUrl/api/missions');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.whereType<Map<String, dynamic>>().toList();
      } else {
        throw Exception('Server-Status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Verbindung zum Server ($baseUrl) fehlgeschlagen.');
    }
  }

  /// Lädt die Detaildaten einer einzelnen Mission vom Server.
  Future<Hunt> getMissionDetails(String missionFileName) async {
    final baseUrl = await _getBaseUrl();
    // Dies ist die korrekte, öffentliche API-Route
    final Uri url = Uri.parse('$baseUrl/api/missions/${Uri.encodeComponent(missionFileName)}');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) {
        final decodedData = json.decode(utf8.decode(response.bodyBytes));
        if (decodedData is Map<String, dynamic>) {
          return Hunt.fromJson(decodedData);
        } else {
          throw Exception('Unerwartete Server-Antwort: Es wurden keine gültigen Missionsdaten empfangen.');
        }
      } else {
        throw Exception('Server-Status ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Laden der Mission fehlgeschlagen. Fehler: $e');
    }
  }
}

