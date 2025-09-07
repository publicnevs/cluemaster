// lib/core/services/api_service.dart

import 'dart:convert';
import 'dart:typed_data';
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/models/server_mission_info.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:archive/archive.dart';

class ApiService {
  static const String _baseUrl = 'https://datenbutler2.synology.me:5002';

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

  // --- Admin Endpoints ---

  Future<List<ServerMissionInfo>> getMissionStatusList() async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/missions');
    debugPrint('[ApiService] Fetching mission status list from: $url');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.body}');
      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        final List<dynamic> data = json.decode(decodedBody);
        return data.map((json) => ServerMissionInfo.fromJson(json)).toList();
      } else {
        final responseBody = utf8.decode(response.bodyBytes);
        throw Exception(
            'Server-Status ${response.statusCode}: ${responseBody.isNotEmpty ? responseBody : response.reasonPhrase}');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      rethrow;
    }
  }

  Future<Uint8List> checkoutMission(String fileName) async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/checkout/${Uri.encodeComponent(fileName)}');
    debugPrint('[ApiService] Checking out mission from: $url');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 30));
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.statusCode}');
      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        // KORREKTUR: Antwort korrekt auslesen
        final responseBody = utf8.decode(response.bodyBytes);
        throw Exception(
            'Server-Status ${response.statusCode}: ${responseBody.isNotEmpty ? responseBody : response.reasonPhrase}');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      rethrow;
    }
  }

  // KORREKTUR: Rückgabetyp von Future<void> zu Future<bool> geändert
  Future<bool> checkinMission(String fileName, Uint8List huntPackage) async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/checkin/$fileName');
    debugPrint('[ApiService] Checking in mission to: $url');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/zip'},
        body: huntPackage,
      ).timeout(const Duration(seconds: 60));

      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.statusCode}');

      if (response.statusCode == 200) {
        return true; // KORREKTUR: Bei Erfolg true zurückgeben
      } else {
        final responseBody = utf8.decode(response.bodyBytes);
        throw Exception(
            'Server-Status ${response.statusCode}: ${responseBody.isNotEmpty ? responseBody : response.reasonPhrase}');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      rethrow;
    }
  }
}

