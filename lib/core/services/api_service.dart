// lib/core/services/api_service.dart

import 'dart:convert';
import 'dart:typed_data'; // Wichtig für Byte-Daten
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/models/server_mission_info.dart'; // NEUER IMPORT
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:archive/archive.dart'; // Wichtig für ZIP-Dateien

class ApiService {
  // Annahme: Die Admin-Routen liegen unter einem eigenen Pfad
  static const String _baseUrl = 'https://datenbutler2.synology.me:5002';

  /// Holt die öffentliche Liste der verfügbaren Missionen.
  Future<List<dynamic>> getMissionList() async {
    final Uri url = Uri.parse('$_baseUrl/api/missions');
    debugPrint('[ApiService] Fetching mission list from: $url');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.body}');

      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        final List<dynamic> data = json.decode(decodedBody);
        return data;
      } else {
        throw Exception('Server-Status ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      rethrow;
    }
  }
  
  /// Lädt die rohen Bytes einer einzelnen Missionsdatei (.cluemaster) herunter.
  Future<Uint8List> getMissionDetailsAsBytes(String missionFileName) async {
    final Uri url = Uri.parse('$_baseUrl/api/missions/${Uri.encodeComponent(missionFileName)}');
    debugPrint('[ApiService] Fetching mission details as BYTES from: $url');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 20));
      debugPrint('[SERVER STATUS for ${url.path}]: ${response.statusCode}');

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw Exception('Server-Status ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
       debugPrint('[SERVER ERROR for ${url.path}]: $e');
      throw Exception('Laden der Mission fehlgeschlagen. Fehler: $e');
    }
  }
  
  /// Eine Hilfsmethode, die getMissionDetailsAsBytes aufruft und das Hunt-Objekt direkt entpackt.
  Future<Hunt> getMissionDetails(String missionFileName) async {
     final bytes = await getMissionDetailsAsBytes(missionFileName);
     final archive = ZipDecoder().decodeBytes(bytes);
     final huntJsonFile = archive.findFile('hunt.json');
      if (huntJsonFile == null) {
        throw Exception("Die Missionsdatei ist beschädigt (hunt.json fehlt).");
      }
      final huntJsonString = utf8.decode(huntJsonFile.content as List<int>);
      return Hunt.fromJson(jsonDecode(huntJsonString));
  }

  // --- NEUE METHODEN FÜR DEN ADMIN WORKFLOW ---

  /// Holt die Liste aller Missionen vom Server, inklusive ihres Sperr-Status.
  Future<List<ServerMissionInfo>> getMissionStatusList() async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/missions/status');
    debugPrint('[ApiService] Fetching mission status list from: $url');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.body}');

      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        final List<dynamic> data = json.decode(decodedBody);
        return data.map((item) => ServerMissionInfo.fromJson(item)).toList();
      } else {
        throw Exception('Server-Status ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      rethrow;
    }
  }

  /// Sendet eine "checkout"-Anfrage an den Server, um eine Mission zu sperren.
  /// Lädt bei Erfolg die Missionsdaten als ZIP herunter und gibt die rohen Bytes zurück.
  Future<Uint8List> checkoutMission(String missionFileName) async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/missions/checkout/${Uri.encodeComponent(missionFileName)}');
    debugPrint('[ApiService] Checking out mission: $url');
    try {
      // Wir senden einen POST-Request, um die Aktion auszulösen. Der Body ist leer.
      final response = await http.post(url).timeout(const Duration(seconds: 20));
      debugPrint('[SERVER STATUS for ${url.path}]: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Der Server sollte bei Erfolg die .cluemaster (ZIP) Datei als Body zurücksenden.
        return response.bodyBytes;
      } else if (response.statusCode == 423) { // HTTP-Status für "Locked"
        // KORREKTUR: Die 'response' ist hier vom Typ http.Response, nicht StreamedResponse.
        // Der Body kann direkt dekodiert werden.
        final responseBody = json.decode(response.body);
        final lockedBy = responseBody['locked_by'] ?? 'jemand anderem';
        throw Exception('Mission ist bereits von $lockedBy gesperrt.');
      }
      else {
        throw Exception('Server-Status ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      rethrow;
    }
  }

  /// Lädt die bearbeitete und gepackte Missionsdatei (.cluemaster) auf den Server hoch.
  Future<void> checkinMission(String missionFileName, Uint8List missionData) async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/missions/checkin/${Uri.encodeComponent(missionFileName)}');
    debugPrint('[ApiService] Checking in mission: $url');
    try {
      // Wir senden die ZIP-Datei als Multipart-Request
      var request = http.MultipartRequest('POST', url);
      request.files.add(http.MultipartFile.fromBytes(
        'file', // Der Feldname, den der Flask-Server erwartet (z.B. 'file')
        missionData,
        filename: missionFileName,
      ));

      final response = await request.send().timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        debugPrint('[ApiService] Mission erfolgreich eingecheckt.');
      } else {
        final responseBody = await response.stream.bytesToString();
        throw Exception('Server-Status ${response.statusCode}: $responseBody');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      rethrow;
    }
  }
}

