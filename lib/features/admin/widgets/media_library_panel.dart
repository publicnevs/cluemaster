// lib/features/admin/widgets/media_library_panel.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'package:clue_master/utils/uri_path_helper.dart';

class MediaLibraryPanel extends StatefulWidget {
  const MediaLibraryPanel({super.key});

  @override
  State<MediaLibraryPanel> createState() => _MediaLibraryPanelState();
}

class _MediaLibraryPanelState extends State<MediaLibraryPanel> {
  Future<List<File>>? _mediaFilesFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Löst das Laden der Dateien aus, wenn das Widget erstellt wird oder sich der HuntProvider ändert
    _loadMediaFiles();
  }

  void _loadMediaFiles() {
    final huntProvider = Provider.of<HuntProvider>(context, listen: false);
    setState(() {
      _mediaFilesFuture = _getMediaFilesForHunt(huntProvider.hunt.name);
    });
  }

  Future<List<File>> _getMediaFilesForHunt(String huntName) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final huntMediaDir = Directory(path.join(appDir.path, huntName, 'media'));

      if (await huntMediaDir.exists()) {
        final files = await huntMediaDir.list().where((item) => item is File).cast<File>().toList();
        // Sortiert die Dateien, sodass die neuesten zuerst erscheinen
        files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
        return files;
      }
    } catch (e) {
      debugPrint("Error loading media files: $e");
    }
    return []; // Gibt eine leere Liste zurück, wenn der Ordner nicht existiert oder ein Fehler auftritt
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _loadMediaFiles,
        tooltip: 'Medien neu laden',
        child: const Icon(Icons.refresh),
      ),
      body: FutureBuilder<List<File>>(
        future: _mediaFilesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Fehler beim Laden der Medien: ${snapshot.error}'));
          }

          final mediaFiles = snapshot.data ?? [];

          if (mediaFiles.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Diese Mission hat noch keine Mediendateien.\nFüge Bilder oder Audio in einer Station hinzu, um sie hier zu sehen.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(8.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: mediaFiles.length,
            itemBuilder: (context, index) {
              final file = mediaFiles[index];
              final extension = path.extension(file.path).toLowerCase();
              final isImage = ['.png', '.jpg', '.jpeg', '.gif'].contains(extension);

              return GridTile(
                footer: GridTileBar(
                  backgroundColor: Colors.black45,
                  title: Text(
                    path.basename(file.path),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade700),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: isImage
                      ? Image.file(file, fit: BoxFit.cover)
                      : const Icon(Icons.audiotrack, size: 48),
                ),
              );
            },
          );
        },
      ),
    );
  }
}