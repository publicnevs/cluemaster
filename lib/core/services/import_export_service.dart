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
      final huntJson = hunt.toJson(); // Start with a JSON representation of the hunt

      // Helper function to process a potential file path
      Future<String?> processPath(String? originalPath) async {
        if (originalPath != null && originalPath.startsWith('file://')) {
          debugPrint("-> Processing path: $originalPath");
          try {
            Uri fileUri = Uri.parse(originalPath);
            String filePath;

            if (Platform.isWindows) {
              // On Windows, toFilePath can be unreliable. We manually construct the path.
              // The path from a file URI will be like /C:/Users/... We need to remove the leading slash.
              filePath = fileUri.path;
              if (filePath.startsWith('/') && filePath.length > 2 && filePath[2] == ':') {
                filePath = filePath.substring(1); // Remove leading '/'
              }
              // Decode URL-encoded characters like %20 for spaces.
              filePath = Uri.decodeFull(filePath);
            } else {
              filePath = fileUri.toFilePath();
            }
            
            debugPrint("  - Converted to file system path: $filePath");
            final file = File(filePath);

            if (await file.exists()) {
              debugPrint("  - File exists. Adding to pack.");
              mediaFilesToPack.add(file);
              return 'media/${path.basename(file.path)}';
            } else {
              debugPrint("  - ⚠️ File does NOT exist. Ignoring.");
              return null;
            }
          } catch (e) {
            debugPrint("  - ❌ Error processing path '$originalPath': $e");
            return originalPath;
          }
        }
        return originalPath;
      }

      // 1. Process Hunt's briefingImageUrl
      huntJson['briefingImageUrl'] = await processPath(hunt.briefingImageUrl);

      // 2. Process all Clues
      for (var entry in hunt.clues.entries) {
        final clue = entry.value;
        final clueJson = huntJson['clues'][entry.key];

        clueJson['content'] = await processPath(clue.content);
        clueJson['backgroundImagePath'] = await processPath(clue.backgroundImagePath);
        
        // Process ItemInteractions within the clue
        if (clue.itemInteractions.isNotEmpty) {
          for (int i = 0; i < clue.itemInteractions.length; i++) {
            final interaction = clue.itemInteractions[i];
            if (interaction.successContentType == 'image') {
              clueJson['itemInteractions'][i]['successContent'] = await processPath(interaction.successContent);
            }
          }
        }
      }
      
      // 3. Process GeofenceTriggers
      if (hunt.geofenceTriggers.isNotEmpty) {
        for (int i = 0; i < hunt.geofenceTriggers.length; i++) {
          final trigger = hunt.geofenceTriggers[i];
          huntJson['geofenceTriggers'][i]['mediaContentPath'] = await processPath(trigger.mediaContentPath);
        }
      }

      // Reset progress for the exported hunt
      huntJson['clues'].forEach((code, clueJson) {
        clueJson['solved'] = false;
        clueJson['hasBeenViewed'] = false;
      });

      debugPrint("Found ${mediaFilesToPack.length} unique media files to pack.");

      // Add all unique media files to the archive, uncompressed
      for (var file in mediaFilesToPack) {
        final bytes = await file.readAsBytes();
        archive.addFile(
            ArchiveFile('media/${path.basename(file.path)}', bytes.length, bytes)..compress = false);
      }

      // Add the modified hunt.json to the archive, uncompressed
      final huntJsonString = jsonEncode(huntJson);
      final huntJsonBytes = utf8.encode(huntJsonString);
      archive.addFile(
          ArchiveFile('hunt.json', huntJsonBytes.length, huntJsonBytes)..compress = false);

      // Create the zip file
      final zipEncoder = ZipEncoder();
      final zipData = zipEncoder.encode(archive);
      if (zipData == null) {
        throw Exception("Fehler beim Erstellen der ZIP-Datei.");
      }

      final sanitizedHuntName = hunt.name.replaceAll(RegExp(r'[\/*?:"<<>>|]'), '_');
      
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
      
      final appDir = await getApplicationDocumentsDirectory();

      // Helper to convert relative media paths back to absolute file paths
      String? convertToLocalPath(String? mediaPath) {
        if (mediaPath != null && mediaPath.startsWith('media/')) {
          return 'file://${appDir.path}/$mediaPath';
        }
        return mediaPath;
      }

      // Extract media files and update paths in the JSON
      for (var file in archive.files) {
        if (file.name.startsWith('media/')) {
          final mediaFile = File('${appDir.path}/${file.name}');
          await mediaFile.create(recursive: true);
          await mediaFile.writeAsBytes(file.content as List<int>);
        }
      }
      
      importedHuntData['briefingImageUrl'] = convertToLocalPath(importedHuntData['briefingImageUrl']);

      (importedHuntData['clues'] as Map<String, dynamic>).forEach((code, clueJson) {
        clueJson['content'] = convertToLocalPath(clueJson['content']);
        clueJson['backgroundImagePath'] = convertToLocalPath(clueJson['backgroundImagePath']);
        
        if (clueJson['itemInteractions'] != null) {
          for (var interactionJson in (clueJson['itemInteractions'] as List)) {
            if (interactionJson['successContentType'] == 'image') {
              interactionJson['successContent'] = convertToLocalPath(interactionJson['successContent']);
            }
          }
        }
      });

      if (importedHuntData['geofenceTriggers'] != null) {
        for (var triggerJson in (importedHuntData['geofenceTriggers'] as List)) {
          triggerJson['mediaContentPath'] = convertToLocalPath(triggerJson['mediaContentPath']);
        }
      }

      Hunt huntToSave = Hunt.fromJson(importedHuntData);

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
