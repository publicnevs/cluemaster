// lib/features/admin/services/editor_media_service.dart

import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import 'package:path/path.dart' as path;

/// Ein Service, der die Logik für Medienauswahl, Aufnahme und Standortabfrage
/// für den AdminEditor kapselt.
class EditorMediaService {
  final _imagePicker = ImagePicker();
  final _uuid = const Uuid();
  final _audioRecorder = FlutterSoundRecorder();

  bool _isRecorderInitialized = false;

  /// Gibt den aktuellen Aufnahmestatus zurück.
  bool get isRecording => _audioRecorder.isRecording;

  /// Muss in initState() aufgerufen werden, um den Recorder vorzubereiten.
  Future<void> initializeRecorder() async {
    if (kIsWeb || Platform.isWindows || Platform.isLinux || Platform.isMacOS) return;
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      throw Exception('Mikrofon-Berechtigung wurde verweigert.');
    }
    await _audioRecorder.openRecorder();
    _isRecorderInitialized = true;
  }

  /// Muss in dispose() aufgerufen werden, um Ressourcen freizugeben.
  void dispose() {
    if (_isRecorderInitialized) {
      _audioRecorder.closeRecorder();
    }
  }

  /// Öffnet die Kamera oder Galerie, um ein Bild oder Video auszuwählen.
  /// Gibt den neuen Dateipfad als String zurück oder null bei Abbruch.
  Future<String?> pickMedia(ImageSource source, String type, {required String huntName}) async {
    // Audio is handled by file_picker on all platforms
    if (type == 'audio') {
      final result = await FilePicker.platform.pickFiles(type: FileType.audio);
      if (result != null && result.files.single.path != null) {
        return _saveMediaFile(result.files.single.path!, result.files.single.name, huntName: huntName);
      }
      return null;
    }

    // Image/Video on Desktop
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      FileType fileType = type == 'image' ? FileType.image : FileType.video;
      final result = await FilePicker.platform.pickFiles(type: fileType);
      if (result != null && result.files.single.path != null) {
        return _saveMediaFile(result.files.single.path!, result.files.single.name, huntName: huntName);
      }
      return null;
    }

    // Image/Video on Mobile
    XFile? mediaFile;
    if (type == 'image') {
      mediaFile = await _imagePicker.pickImage(source: source, imageQuality: 80);
    } else if (type == 'video') {
      mediaFile = await _imagePicker.pickVideo(source: source);
    }

    if (mediaFile != null) {
      return _saveMediaFile(mediaFile.path, mediaFile.name, huntName: huntName);
    }

    return null;
  }

  /// Startet oder stoppt eine Audio-Aufnahme.
  /// Gibt den Dateipfad als String zurück, wenn die Aufnahme beendet wird.
  Future<String?> toggleRecording({required String huntName}) async {
    if (!_isRecorderInitialized) return null;

    if (_audioRecorder.isRecording) {
      final pathValue = await _audioRecorder.stopRecorder();
      if (pathValue != null) {
        return _saveMediaFile(pathValue, 'audio_aufnahme.m4a', huntName: huntName);
      }
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = path.join(dir.path, '${_uuid.v4()}.m4a');
      await _audioRecorder.startRecorder(toFile: filePath, codec: Codec.aacMP4);
    }
    return null;
  }

  /// Wählt ein Hintergrundbild für GPS-Rätsel aus.
  /// Gibt den neuen Dateipfad als String zurück oder null bei Abbruch.
  Future<String?> pickGpsBackgroundImage({required String huntName}) async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null && result.files.single.path != null) {
        return _saveMediaFile(result.files.single.path!, result.files.single.name, huntName: huntName);
      }
    } else {
      final XFile? image =
          await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (image != null) {
        return _saveMediaFile(image.path, image.name, huntName: huntName);
      }
    }
    return null;
  }

  /// Holt die aktuelle GPS-Position des Geräts.
  /// Gibt ein `Position`-Objekt zurück oder wirft eine Exception bei Fehlern.
  Future<Position> getCurrentLocation() async {
    var permission = await Permission.location.request();
    if (permission.isGranted) {
      return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    } else {
      throw Exception('Standort-Berechtigung wurde verweigert.');
    }
  }

  /// Interne Methode, um eine ausgewählte Mediendatei in den App-Ordner zu kopieren.
  Future<String> _saveMediaFile(String originalPath, String originalName, {required String huntName}) async {
    final dir = await getApplicationDocumentsDirectory();
    // NEU: Erstellt einen Unterordner für die Mission
    final huntMediaDir = Directory(path.join(dir.path, huntName, 'media'));
    await huntMediaDir.create(recursive: true);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(originalName)}';
    final newPath = path.join(huntMediaDir.path, fileName);
    await File(originalPath).copy(newPath);
    // Use Uri.file to correctly create a platform-agnostic file URI
    return Uri.file(newPath).toString();
  }
}