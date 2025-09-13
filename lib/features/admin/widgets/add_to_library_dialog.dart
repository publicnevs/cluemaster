// lib/features/admin/widgets/add_to_library_dialog.dart

import 'dart:convert';
import 'dart:io';
import 'package:clue_master/core/services/api_service.dart';
import 'package:clue_master/data/models/library_component.dart';
import 'package:clue_master/utils/uri_path_helper.dart';
import 'package:flutter/material.dart';

class AddToLibraryDialog extends StatefulWidget {
  final LibraryComponentType type;
  final Map<String, dynamic> componentData;
  final String initialDisplayName;

  const AddToLibraryDialog({
    super.key,
    required this.type,
    required this.componentData,
    required this.initialDisplayName,
  });

  @override
  State<AddToLibraryDialog> createState() => _AddToLibraryDialogState();
}

class _AddToLibraryDialogState extends State<AddToLibraryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  late TextEditingController _displayNameController;
  late TextEditingController _descriptionController;
  late TextEditingController _tagsController;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(text: widget.initialDisplayName);
    _descriptionController = TextEditingController();
    _tagsController = TextEditingController();
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  /// Recursively searches a map or list for file paths and uploads them.
  Future<dynamic> _processMedia(dynamic data) async {
    if (data is Map<String, dynamic>) {
      final newMap = <String, dynamic>{};
      for (var key in data.keys) {
        newMap[key] = await _processMedia(data[key]);
      }
      return newMap;
    } else if (data is List) {
      final newList = [];
      for (var item in data) {
        newList.add(await _processMedia(item));
      }
      return newList;
    } else if (data is String && data.startsWith('file://')) {
      final file = File(uriToCorrectFilePath(data));
      if (await file.exists()) {
        final serverPath = await _apiService.uploadMediaForLibrary(file);
        // On failure, we keep the original path to not break the local copy.
        // The server-side component will just have a non-working link.
        return serverPath ?? data;
      }
    }
    return data;
  }


  Future<void> _saveToLibrary() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Process media files: find local file paths and upload them
      final processedData = await _processMedia(widget.componentData) as Map<String, dynamic>;

      // 2. Create the library component with the server-side media paths
      final component = LibraryComponent.fromComponent(
        type: widget.type,
        displayName: _displayNameController.text.trim(),
        description: _descriptionController.text.trim(),
        tags: _tagsController.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
        author: 'Sven', // Hardcoded for now
        componentData: processedData,
      );

      // 3. Upload the component metadata
      final success = await _apiService.uploadLibraryComponent(component);

      if (success) {
        if (mounted) {
          Navigator.of(context).pop(true); // Return true on success
        }
      } else {
        throw Exception('Server hat die Anfrage abgelehnt.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Fehler: ${e.toString()}';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Zur Bibliothek hinzufügen'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _displayNameController,
                decoration: const InputDecoration(
                  labelText: 'Anzeigename*',
                  hintText: 'Ein beschreibender Name für die Bibliothek',
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Name ist ein Pflichtfeld.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Beschreibung*',
                  hintText: 'Was macht dieser Baustein? Wofür ist er gut?',
                ),
                maxLines: 3,
                 validator: (value) => (value == null || value.trim().isEmpty) ? 'Beschreibung ist ein Pflichtfeld.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  labelText: 'Tags (Komma-getrennt)',
                  hintText: 'z.B. Logikrätsel, Braunschweig, Außenbereich',
                ),
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 16.0),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent)),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        FilledButton.icon(
          onPressed: _isLoading ? null : _saveToLibrary,
          icon: const Icon(Icons.cloud_upload_outlined),
          label: const Text('Hochladen'),
        ),
      ],
    );
  }
}
