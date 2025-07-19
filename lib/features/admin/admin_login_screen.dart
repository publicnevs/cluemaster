// ============================================================
// Datei: lib/features/admin/admin_dashboard_screen.dart
// ============================================================

// ============================================================
// SECTION: Imports
// ============================================================
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:archive/archive_io.dart';                   // ZIP-Erstellung
import 'package:path_provider/path_provider.dart';          // Dokument- & Temp-Verzeichnis
import 'package:permission_handler/permission_handler.dart';// Runtime-Permissions
import 'package:file_picker/file_picker.dart';              // Datei-Picker für Import

import '../../core/services/clue_service.dart';
import '../../data/models/clue.dart';
import 'admin_editor_screen.dart';

// ============================================================
// SECTION: AdminDashboardScreen Widget
// ============================================================
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

// ============================================================
// SECTION: State & Controller
// ============================================================
class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ClueService _clueService = ClueService();
  Map<String, Clue> _clues = {};

// ============================================================
// SECTION: Lifecycle
// ============================================================
  @override
  void initState() {
    super.initState();
    _loadClues();
  }

// ============================================================
// SECTION: Helper-Methoden
// ============================================================

  Future<void> _loadClues() async {
    final loaded = await _clueService.loadClues();
    setState(() => _clues = loaded);
  }

  Future<void> _deleteClue(String code) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text('Hinweis "$code" wirklich löschen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Löschen')),
        ],
      ),
    );
    if (confirm == true) {
      _clues.remove(code);
      await _clueService.saveClues(_clues);
      await _loadClues();
    }
  }

  Future<void> _openEditor({String? codeToEdit}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminEditorScreen(
          codeToEdit: codeToEdit,
          existingClue: codeToEdit != null ? _clues[codeToEdit] : null,
          onSave: (updatedMap) async {
            final merged = Map<String, Clue>.from(_clues)..addAll(updatedMap);
            if (codeToEdit != null && updatedMap.keys.first != codeToEdit) {
              merged.remove(codeToEdit);
            }
            await _clueService.saveClues(merged);
            await _loadClues();
          },
        ),
      ),
    );
  }

  Future<void> _resetSolvedFlags() async {
    final resetMap = _clues.map((code, clue) {
      clue.solved = false;
      return MapEntry(code, clue);
    });
    await _clueService.saveClues(resetMap);
    await _loadClues();
  }

// ============================================================
// SECTION: Storage-Permission sicherstellen
// ============================================================
  Future<bool> _ensureStoragePermission() async {
    if (!Platform.isAndroid) return true;

    // Android 11+ (SDK 30+) benötigt MANAGE_EXTERNAL_STORAGE
    final sdkInt = (await Permission.manageExternalStorage.status).isDenied ||
                   (await Permission.manageExternalStorage.status).isPermanentlyDenied
        ? 30
        : 0;
    if (sdkInt >= 30) {
      if (!await Permission.manageExternalStorage.isGranted) {
        await openAppSettings();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bitte in den Einstellungen „Alle Dateien zulassen“ aktivieren'),
            duration: Duration(seconds: 4),
          ),
        );
        return false;
      }
    } else {
      // Android ≤ 10
      if (!await Permission.storage.isGranted) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Speicherzugriff verweigert')),
          );
          return false;
        }
      }
    }
    return true;
  }

// ============================================================
// SECTION: Export als ZIP ins Downloads-Verzeichnis
// ============================================================
  Future<void> _exportDataPackage() async {
    // 1) Berechtigung sicherstellen
    if (!await _ensureStoragePermission()) return;

    // 2) Nutzer-Feedback
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export gestartet')),
    );

    // 3) Quell- & Ziel-Verzeichnisse
    final docsDir = await getApplicationDocumentsDirectory();
    final tempDir = await getTemporaryDirectory();
    final zipName = 'clues_export_${DateTime.now().millisecondsSinceEpoch}.zip';
    final zipFile = File('${tempDir.path}/$zipName');

    // 4) ZIP erzeugen
    final encoder = ZipFileEncoder();
    try {
      encoder.create(zipFile.path);
      final entries = Directory(docsDir.path)
          .listSync()
          .whereType<File>()
          .where((f) {
            final ext = f.path.split('.').last.toLowerCase();
            return ext == 'json' ||
                ['jpg', 'jpeg', 'png', 'gif', 'mp4', 'm4a'].contains(ext);
          });
      for (var file in entries) {
        encoder.addFile(file);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim ZIP-Erstellen: $e')),
      );
      encoder.close();
      return;
    }
    encoder.close();

    // 5) ZIP ins Download-Verzeichnis kopieren
    try {
      final downloadsDirs = await getExternalStorageDirectories(
        type: StorageDirectory.downloads,
      );
      if (downloadsDirs == null || downloadsDirs.isEmpty) {
        throw 'Kein Download-Ordner gefunden';
      }
      final targetPath = '${downloadsDirs.first.path}/$zipName';
      await zipFile.copy(targetPath);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ZIP gespeichert: $targetPath')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Speichern fehlgeschlagen: $e')),
      );
    }

    // 6) Tempdatei löschen
    if (await zipFile.exists()) {
      await zipFile.delete();
    }
  }

// ============================================================
// SECTION: Import aus ZIP (mit archive-Paket)
// ============================================================
  Future<void> _importDataPackage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );
    if (result?.files.single.path == null) return;

    final zipPath = result!.files.single.path!;
    final docsDir = await getApplicationDocumentsDirectory();

    try {
      final inputStream = InputFileStream(zipPath);
      final archive = ZipDecoder().decodeBuffer(inputStream);
      for (final file in archive) {
        if (file.isFile) {
          final outFile = File('${docsDir.path}/${file.name}');
          await outFile.parent.create(recursive: true);
          await outFile.writeAsBytes(file.content as List<int>);
        }
      }
      await _loadClues();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Daten erfolgreich importiert')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import fehlgeschlagen: $e')),
      );
    }
  }

// ============================================================
// SECTION: Build-Method (UI-Aufbau)
// ============================================================
  @override
  Widget build(BuildContext context) {
    final codes = _clues.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.archive),
            tooltip: 'Export (ZIP)',
            onPressed: _exportDataPackage,
          ),
          IconButton(
            icon: const Icon(Icons.unarchive),
            tooltip: 'Import (ZIP)',
            onPressed: _importDataPackage,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Alle als offen markieren',
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Zurücksetzen'),
                  content: const Text('Alle Hinweise als ungelöst markieren?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('OK')),
                  ],
                ),
              );
              if (ok == true) await _resetSolvedFlags();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _openEditor(),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: codes.length,
        itemBuilder: (_, i) {
          final code = codes[i];
          final clue = _clues[code]!;
          return ListTile(
            title: Text(code),
            subtitle: Text('${clue.type}${clue.solved ? ' (gefunden)' : ''}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.edit), onPressed: () => _openEditor(codeToEdit: code)),
                IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteClue(code)),
              ],
            ),
          );
        },
      ),
    );
  }
}
