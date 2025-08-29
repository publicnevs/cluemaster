// lib/core/services/import_export_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';

/// Service for handling the import and export of hunt data.
class ImportExportService {
  final HuntRepository _huntRepository = HuntRepository();

  Future<void> exportHunt(Hunt hunt, BuildContext context) async {
    try {
      final archive = Archive();
      final mediaFilesToPack = <File>{};

      final exportHunt = Hunt.fromJson(hunt.toJson());
      final Map<String, Clue> updatedClues = {};

      for (var entry in exportHunt.clues.entries) {
        final clue = entry.value;
        String newContent = clue.content;

        if (clue.content.startsWith('file://')) {
          try {
            final fileUri = Uri.parse(clue.content);
            // Uri.toFilePath() handles platform-specific path conversion correctly.
            final filePath = fileUri.toFilePath(windows: Platform.isWindows);
            final file = File(filePath);

            if (await file.exists()) {
              mediaFilesToPack.add(file);
              // Use path.basename to be safe
              newContent = 'media/${path.basename(file.path)}';
            } else {
              debugPrint("⚠️ Datei nicht gefunden, wird ignoriert: ${file.path}");
            }
          } catch (e) {
            debugPrint("❌ Fehler beim Verarbeiten des Dateipfads '${clue.content}': $e");
          }
        }
        
        final clueJson = clue.toJson();
        clueJson['content'] = newContent;
        clueJson['solved'] = false;
        clueJson['hasBeenViewed'] = false;
        updatedClues[entry.key] = Clue.fromJson(entry.key, clueJson);
      }
      exportHunt.clues = updatedClues;

      for (var file in mediaFilesToPack) {
        final bytes = await file.readAsBytes();
        archive.addFile(
            ArchiveFile('media/${file.path.split('/').last}', bytes.length, bytes));
      }

      final huntJsonString = jsonEncode(exportHunt.toJson());
      archive.addFile(
          ArchiveFile('hunt.json', huntJsonString.length, utf8.encode(huntJsonString)));

      final zipEncoder = ZipEncoder();
      final zipData = zipEncoder.encode(archive);
      if (zipData == null) {
        throw Exception("Fehler beim Erstellen der ZIP-Datei.");
      }

      final sanitizedHuntName = hunt.name.replaceAll(RegExp(r'[\/*?:"<>|]'), '_');
      
      // Platform-specific export logic
      if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        // Desktop: Save file dialog
        final String? outputFile = await FilePicker.platform.saveFile(
          dialogTitle: 'Bitte wählen Sie einen Speicherort:',
          fileName: '$sanitizedHuntName.cluemaster',
        );

        if (outputFile != null) {
          final file = File(outputFile);
          await file.writeAsBytes(zipData);
        }
      } else {
        // Mobile: Share sheet
        final tempDir = await getTemporaryDirectory();
        final exportFile = File('${tempDir.path}/$sanitizedHuntName.cluemaster');
        await exportFile.writeAsBytes(zipData);

        if (!context.mounted) return;
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) {
          await Share.shareXFiles(
            [XFile(exportFile.path)],
            text: 'Hier ist die Mission "${hunt.name}"!',
            sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
          );
        } else {
          await Share.shareXFiles(
            [XFile(exportFile.path)],
            text: 'Hier ist die Mission "${hunt.name}"!',
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Fehler beim Exportieren der Jagd: $e");
      rethrow;
    }
  }

  Future<String?> importHunt() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result == null || result.files.single.path == null) {
      return null;
    }

    try {
      final importFile = File(result.files.single.path!);
      
      if (!importFile.path.toLowerCase().endsWith('.cluemaster')) {
          throw Exception("Die ausgewählte Datei ist keine .cluemaster-Datei.");
      }

      final bytes = await importFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      final huntJsonFile = archive.findFile('hunt.json');
      if (huntJsonFile == null) throw Exception("Datei 'hunt.json' nicht im Archiv gefunden.");
      
      final huntJsonString = utf8.decode(huntJsonFile.content as List<int>);
      final importedHuntData = jsonDecode(huntJsonString);
      Hunt huntToSave = Hunt.fromJson(importedHuntData);

      final appDir = await getApplicationDocumentsDirectory();
      for (var file in archive.files) {
        if (file.name.startsWith('media/')) {
          final mediaFile = File('${appDir.path}/${file.name}');
          await mediaFile.create(recursive: true);
          await mediaFile.writeAsBytes(file.content as List<int>);
        }
      }

      final Map<String, Clue> updatedClues = {};
      for (var entry in huntToSave.clues.entries) {
        final clue = entry.value;
        String newContent = clue.content;
        if (clue.content.startsWith('media/')) {
          newContent = 'file://${appDir.path}/${clue.content}';
        }
        final clueJson = clue.toJson();
        clueJson['content'] = newContent;
        updatedClues[entry.key] = Clue.fromJson(entry.key, clueJson);
      }
      huntToSave.clues = updatedClues;

      final allHunts = await _huntRepository.loadHunts();
      
      if (allHunts.any((h) => h.name.toLowerCase() == huntToSave.name.toLowerCase())) {
        String originalName = huntToSave.name;
        int counter = 1;
        String newName;
        do {
          newName = '$originalName ($counter)';
          counter++;
        } while (allHunts.any((h) => h.name.toLowerCase() == newName.toLowerCase()));
        
        huntToSave = Hunt(
          name: newName,
          clues: huntToSave.clues,
          briefingText: huntToSave.briefingText,
          briefingImageUrl: huntToSave.briefingImageUrl,
          targetTimeInMinutes: huntToSave.targetTimeInMinutes,
          items: huntToSave.items,
          startingItemIds: huntToSave.startingItemIds,
          geofenceTriggers: huntToSave.geofenceTriggers,
          primaryColorHex: huntToSave.primaryColorHex,
          fontFamily: huntToSave.fontFamily,
          clueOrder: huntToSave.clueOrder,
        );
      }

      allHunts.add(huntToSave);
      await _huntRepository.saveHunts(allHunts);
      
      return huntToSave.name;
    } catch (e) {
      debugPrint("❌ Fehler beim Importieren der Jagd: $e");
      return "ERROR";
    }
  }
}