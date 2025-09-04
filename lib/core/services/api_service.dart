// lib/core/services/api_service.dart

import 'dart:convert';
import 'package:clue_master/data/models/hunt.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

class ApiService {
  // Die öffentliche Adresse für den Zugriff von außerhalb
  static const String _publicBaseUrl = 'https://datenbutler2epmok.quickconnect.to:5002';
  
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
  Future<List<String>> getMissionList() async {
    final baseUrl = await _getBaseUrl();
    final Uri url = Uri.parse('$baseUrl/api/missions');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<String>();
      } else {
        throw Exception('Server-Status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Verbindung zum Server ($baseUrl) fehlgeschlagen: $e');
    }
  }

  /// Lädt die Detaildaten einer einzelnen Mission vom Server.
  Future<Hunt> getMissionDetails(String missionFileName) async {
    final baseUrl = await _getBaseUrl();
    final Uri url = Uri.parse('$baseUrl/api/missions/${Uri.encodeComponent(missionFileName)}');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final String jsonString = utf8.decode(response.bodyBytes);
        final Map<String, dynamic> data = json.decode(jsonString);
        return Hunt.fromJson(data);
      } else {
        throw Exception('Server-Status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Verbindung zum Server ($baseUrl) fehlgeschlagen: $e');
    }
  }
}