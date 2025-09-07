// lib/core/services/api_service.dart

import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:typed_data';
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/models/server_mission_info.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:archive/archive.dart';

class ApiService {
  static const String _baseUrl = 'https://datenbutler2.synology.me:5002';

  // --- Helper-Funktion ---
  /// Ermittelt einen lesbaren Gerätenamen.
  Future<String> _getDeviceIdentifier() async {
    final deviceInfo = DeviceInfoPlugin();
    String deviceIdentifier = 'Unbekanntes Gerät';
    try {
      if (kIsWeb) {
        deviceIdentifier = 'Web Browser';
      } else {
        if (Platform.isAndroid) {
          final androidInfo = await deviceInfo.androidInfo;
          deviceIdentifier = '${androidInfo.manufacturer} ${androidInfo.model}';
        } else if (Platform.isIOS) {
          final iosInfo = await deviceInfo.iosInfo;
          deviceIdentifier = iosInfo.name; // z.B. "Svens iPhone"
        } else if (Platform.isWindows) {
          final windowsInfo = await deviceInfo.windowsInfo;
          deviceIdentifier = windowsInfo.computerName;
        }
      }
    } catch (e) {
      debugPrint("Fehler beim Abrufen der Geräteinformationen: $e");
    }
    return deviceIdentifier;
  }


  // --- Spieler-Endpunkte ---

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

  // --- Admin-Endpunkte ---

  Future<List<ServerMissionInfo>> getMissionStatusList() async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/missions');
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

  Future<Uint8List> checkoutMission(String missionFileName) async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/checkout/${Uri.encodeComponent(missionFileName)}');
    debugPrint('[ApiService] Checking out mission from: $url');

    try {
      // NEU: Sendet den Gerätenamen im Header mit
      final deviceIdentifier = await _getDeviceIdentifier();
      final response = await http.get(
        url,
        headers: {
          'X-Admin-Device': deviceIdentifier,
        },
      ).timeout(const Duration(seconds: 20));
      
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.statusCode}');

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        final errorBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception('Server-Status ${response.statusCode}: ${errorBody['error']}');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      rethrow;
    }
  }

  Future<bool> checkinMission(String fileName, Uint8List missionData) async {
    final url = Uri.parse('$_baseUrl/api/admin/checkin/${Uri.encodeComponent(fileName)}');
    debugPrint('[ApiService] Checking in mission to: $url');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/octet-stream'},
        body: missionData,
      ).timeout(const Duration(seconds: 30));

      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      return false;
    }
  }
}

