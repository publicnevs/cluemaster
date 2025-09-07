// lib/core/services/api_service.dart

import 'dart:convert';
import 'dart:typed_data';
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/models/server_mission_info.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:archive/archive.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io' show Platform;

class ApiService {
  // Statische Instanz für den Gerätenamen, um ihn nur einmal abzufragen
  static String? _deviceName;
  static const String _baseUrl = 'https://datenbutler2.synology.me:5002';

  // Holt den Gerätenamen und speichert ihn für die Sitzung
  Future<String> _getDeviceName() async {
    if (_deviceName != null) return _deviceName!;
    
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    try {
      if (kIsWeb) {
        _deviceName = 'WebApp';
      } else if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        _deviceName = '${androidInfo.manufacturer} ${androidInfo.model}';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        _deviceName = iosInfo.name;
      } else if (Platform.isWindows) {
        WindowsDeviceInfo windowsInfo = await deviceInfo.windowsInfo;
        _deviceName = windowsInfo.computerName;
      } else {
        _deviceName = 'Desktop Admin';
      }
    } catch (e) {
      _deviceName = 'Admin-Gerät';
    }
    return _deviceName!;
  }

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
  
  Future<List<ServerMissionInfo>> getMissionStatusList() async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/missions');
    debugPrint('[ApiService] Fetching mission status list from: $url');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.body}');
       if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((json) => ServerMissionInfo.fromJson(json)).toList();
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

    final deviceName = await _getDeviceName();

    try {
      final response = await http.get(
        url,
        headers: { 'X-Admin-Device': deviceName },
      ).timeout(const Duration(seconds: 20));
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.statusCode}');

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception('Server-Status ${response.statusCode}: ${errorBody['error']}');
      }
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      rethrow;
    }
  }

  Future<bool> checkinMission(String fileName, Uint8List huntPackage) async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/checkin/${Uri.encodeComponent(fileName)}');
    debugPrint('[ApiService] Checking in mission to: $url');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/octet-stream'},
        body: huntPackage,
      ).timeout(const Duration(seconds: 60));
      
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.statusCode}');
      return response.statusCode == 200;

    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      return false;
    }
  }

  Future<bool> forceUnlockMission(String missionFileName) async {
    final Uri url = Uri.parse('$_baseUrl/api/admin/force-unlock/${Uri.encodeComponent(missionFileName)}');
    debugPrint('[ApiService] Forcing unlock for: $url');
    try {
      final response = await http.post(url).timeout(const Duration(seconds: 15));
      debugPrint('[SERVER RESPONSE for ${url.path}]: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('[SERVER ERROR for ${url.path}]: $e');
      return false;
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
}

