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

/// Ein Service, der die Funktionalität zum Importieren und Exportieren von
/// Schnitzeljagden (`Hunt`) kapselt.
///
/// Dieser Service ermöglicht es Benutzern, ihre erstellten Jagden als einzelne
/// `.cluemaster`-Datei zu speichern und zu teilen. Diese Datei ist ein ZIP-Archiv,
/// das eine `hunt.json` mit allen Metadaten und einen `media`-Ordner mit allen
/// zugehörigen Bild-, Audio- und Videodateien enthält.
class ImportExportService {
  final HuntRepository _huntRepository = HuntRepository();

  /// Exportiert eine gegebene [Hunt] in eine `.cluemaster`-Datei.
  ///
  /// Der Prozess umfasst:
  /// 1. Sammeln aller Mediendateien, die in der Jagd verwendet werden.
  /// 2. Ersetzen der absoluten Dateipfade in der JSON-Darstellung der Jagd
  ///    durch relative Pfade (z.B. `media/bild.png`).
  /// 3. Zurücksetzen des Fortschritts der Jagd (gelöste Hinweise etc.).
  /// 4. Erstellen eines ZIP-Archivs, das die modifizierte `hunt.json` und
  ///    alle Mediendateien enthält.
  /// 5. Öffnen eines "Speichern"-Dialogs auf Desktop-Plattformen oder eines
  ///    "Teilen"-Dialogs auf mobilen Plattformen.
  ///
  /// - [hunt]: Die zu exportierende [Hunt].
  /// - [context]: Der [BuildContext] des aufrufenden Widgets, wird für den
  ///   mobilen Teilen-Dialog benötigt.
  Future<void> exportHunt(Hunt hunt, BuildContext context) async {
    try {
      final archive = Archive();
      final mediaFilesToPack = <File>{};
      final huntJson =
          hunt.toJson(); // Beginnt mit einer JSON-Repräsentation der Jagd

      // Hilfsfunktion zur Verarbeitung eines potenziellen Dateipfads
      Future<String?> processPath(String? originalPath) async {
        if (originalPath != null && originalPath.startsWith('file://')) {
          debugPrint("-> Processing path: $originalPath");
          try {
            Uri fileUri = Uri.parse(originalPath);
            String filePath;

            if (Platform.isWindows) {
              // Auf Windows kann toFilePath unzuverlässig sein. Wir konstruieren den Pfad manuell.
              filePath = fileUri.path;
              if (filePath.startsWith('/') &&
                  filePath.length > 2 &&
                  filePath[2] == ':') {
                filePath = filePath.substring(1); // Führenden '/' entfernen
              }
              filePath = Uri.decodeFull(filePath); // URL-kodierte Zeichen dekodieren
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

      // 1. BriefingImageUrl der Jagd verarbeiten
      huntJson['briefingImageUrl'] = await processPath(hunt.briefingImageUrl);

      // 2. Alle Hinweise verarbeiten
      for (var entry in hunt.clues.entries) {
        final clue = entry.value;
        final clueJson = huntJson['clues'][entry.key];

        clueJson['content'] = await processPath(clue.content);
        clueJson['backgroundImagePath'] =
            await processPath(clue.backgroundImagePath);

        // ItemInteractions innerhalb des Hinweises verarbeiten
        if (clue.itemInteractions.isNotEmpty) {
          for (int i = 0; i < clue.itemInteractions.length; i++) {
            final interaction = clue.itemInteractions[i];
            if (interaction.successContentType == 'image') {
              clueJson['itemInteractions'][i]['successContent'] =
                  await processPath(interaction.successContent);
            }
          }
        }
      }

      // 3. GeofenceTriggers verarbeiten
      if (hunt.geofenceTriggers.isNotEmpty) {
        for (int i = 0; i < hunt.geofenceTriggers.length; i++) {
          final trigger = hunt.geofenceTriggers[i];
          huntJson['geofenceTriggers'][i]['mediaContentPath'] =
              await processPath(trigger.mediaContentPath);
        }
      }

      // Fortschritt für die exportierte Jagd zurücksetzen
      huntJson['clues'].forEach((code, clueJson) {
        clueJson['solved'] = false;
        clueJson['hasBeenViewed'] = false;
      });

      debugPrint(
          "Found ${mediaFilesToPack.length} unique media files to pack.");

      // Alle einzigartigen Mediendateien unkomprimiert zum Archiv hinzufügen
      for (var file in mediaFilesToPack) {
        final bytes = await file.readAsBytes();
        archive.addFile(ArchiveFile(
            'media/${path.basename(file.path)}', bytes.length, bytes)
          ..compress = false);
      }

      // Die modifizierte hunt.json unkomprimiert zum Archiv hinzufügen
      final huntJsonString = jsonEncode(huntJson);
      final huntJsonBytes = utf8.encode(huntJsonString);
      archive.addFile(
          ArchiveFile('hunt.json', huntJsonBytes.length, huntJsonBytes)
            ..compress = false);

      // ZIP-Datei erstellen
      final zipEncoder = ZipEncoder();
      final zipData = zipEncoder.encode(archive);
      if (zipData == null) {
        throw Exception("Fehler beim Erstellen der ZIP-Datei.");
      }

      final sanitizedHuntName =
          hunt.name.replaceAll(RegExp(r'[\/*?:"<>|]'), '_');

      // Plattformspezifische Exportlogik
      if (!kIsWeb &&
          (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        // Desktop: Datei-Speichern-Dialog
        final String? outputFile = await FilePicker.platform.saveFile(
          dialogTitle: 'Bitte wählen Sie einen Speicherort:',
          fileName: '$sanitizedHuntName.cluemaster',
        );

        if (outputFile != null) {
          final file = File(outputFile);
          await file.writeAsBytes(zipData);
        }
      } else {
        // Mobil: Teilen-Dialog
        final tempDir = await getTemporaryDirectory();
        final exportFile =
            File('${tempDir.path}/$sanitizedHuntName.cluemaster');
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

  /// Importiert eine `.cluemaster`-Datei in die App.
  ///
  /// Der Prozess umfasst:
  /// 1. Öffnen eines Datei-Auswahl-Dialogs.
  /// 2. Entpacken des ZIP-Archivs.
  /// 3. Extrahieren der `hunt.json` und aller Mediendateien in das
  ///    Anwendungsverzeichnis.
  /// 4. Konvertieren der relativen Medienpfade in der JSON-Datei zurück in
  ///    absolute lokale Dateipfade.
  /// 5. Erstellen eines neuen [Hunt]-Objekts aus den modifizierten JSON-Daten.
  /// 6. Überprüfen, ob bereits eine Jagd mit demselben Namen existiert. Wenn ja,
  ///    wird die importierte Jagd umbenannt (z.B. "Meine Jagd (1)").
  /// 7. Speichern der neuen Jagd in der Liste der verfügbaren Jagden.
  ///
  /// Gibt den Namen der importierten Jagd zurück oder `null`, wenn der Benutzer
  /// den Importvorgang abbricht. Gibt "ERROR" zurück, wenn ein Fehler auftritt.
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
      if (huntJsonFile == null)
        throw Exception("Datei 'hunt.json' nicht im Archiv gefunden.");

      final huntJsonString = utf8.decode(huntJsonFile.content as List<int>);
      final importedHuntData = jsonDecode(huntJsonString);

      final appDir = await getApplicationDocumentsDirectory();

      // Hilfsfunktion zur Konvertierung von relativen Medienpfaden in absolute Dateipfade
      String? convertToLocalPath(String? mediaPath) {
        if (mediaPath != null && mediaPath.startsWith('media/')) {
          return 'file://${appDir.path}/$mediaPath';
        }
        return mediaPath;
      }

      // Mediendateien extrahieren und Pfade in der JSON aktualisieren
      for (var file in archive.files) {
        if (file.name.startsWith('media/')) {
          final mediaFile = File('${appDir.path}/${file.name}');
          await mediaFile.create(recursive: true);
          await mediaFile.writeAsBytes(file.content as List<int>);
        }
      }

      importedHuntData['briefingImageUrl'] =
          convertToLocalPath(importedHuntData['briefingImageUrl']);

      (importedHuntData['clues'] as Map<String, dynamic>)
          .forEach((code, clueJson) {
        clueJson['content'] = convertToLocalPath(clueJson['content']);
        clueJson['backgroundImagePath'] =
            convertToLocalPath(clueJson['backgroundImagePath']);

        if (clueJson['itemInteractions'] != null) {
          for (var interactionJson in (clueJson['itemInteractions'] as List)) {
            if (interactionJson['successContentType'] == 'image') {
              interactionJson['successContent'] =
                  convertToLocalPath(interactionJson['successContent']);
            }
          }
        }
      });

      if (importedHuntData['geofenceTriggers'] != null) {
        for (var triggerJson in (importedHuntData['geofenceTriggers'] as List)) {
          triggerJson['mediaContentPath'] =
              convertToLocalPath(triggerJson['mediaContentPath']);
        }
      }

      Hunt huntToSave = Hunt.fromJson(importedHuntData);

      final allHunts = await _huntRepository.loadHunts();

      if (allHunts
          .any((h) => h.name.toLowerCase() == huntToSave.name.toLowerCase())) {
        String originalName = huntToSave.name;
        int counter = 1;
        String newName;
        do {
          newName = '$originalName ($counter)';
          counter++;
        } while (allHunts
            .any((h) => h.name.toLowerCase() == newName.toLowerCase()));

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