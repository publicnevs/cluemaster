// lib/features/admin/admin_hunt_settings_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/services/ai_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import 'services/editor_media_service.dart';
import 'widgets/ai_image_generator_dialog.dart';

class AdminHuntSettingsScreen extends StatefulWidget {
  final Hunt? hunt;
  final List<String> existingHuntNames;
  final VoidCallback onHuntSaved; // Callback to notify the parent

  const AdminHuntSettingsScreen({
    super.key,
    this.hunt,
    this.existingHuntNames = const [],
    required this.onHuntSaved,
  });

  @override
  State<AdminHuntSettingsScreen> createState() =>
      _AdminHuntSettingsScreenState();
}

class _AdminHuntSettingsScreenState extends State<AdminHuntSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _huntRepository = HuntRepository();
  final _mediaService = EditorMediaService();
  final _aiService = AiService();

  late TextEditingController _nameController;
  late TextEditingController _briefingTextController;
  String? _briefingImagePath;

  // Helper to check if we are creating a new hunt
  bool get _isCreatingNewHunt => widget.hunt == null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.hunt?.name ?? '');
    _briefingTextController =
        TextEditingController(text: widget.hunt?.briefingText ?? '');
    _briefingImagePath = widget.hunt?.briefingImageUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _briefingTextController.dispose();
    super.dispose();
  }

  Future<void> _handleImageSelection(Future<String?> Function() getImage) async {
    final newPath = await getImage();
    if (newPath != null) {
      setState(() {
        _briefingImagePath = newPath;
      });
    }
  }

  Future<String?> _pickImageFromCamera() async {
    return await _mediaService.pickMedia(ImageSource.camera, 'image');
  }

  Future<String?> _pickImageFromGallery() async {
    return await _mediaService.pickMedia(ImageSource.gallery, 'image');
  }

  Future<String?> _generateAiImage() async {
    final imagePath = await showDialog<String>(
      context: context,
      builder: (_) => AiImageGeneratorDialog(aiService: _aiService),
    );
    if (imagePath != null) {
      return 'file://$imagePath';
    }
    return null;
  }

  Future<void> _saveHunt() async {
    if (_formKey.currentState!.validate()) {
      final allHunts = await _huntRepository.loadHunts();

      Hunt updatedHunt;

      if (_isCreatingNewHunt) {
        // QUICK-SETUP: Create a new hunt with STARTX and FINALE
        updatedHunt = Hunt(
          name: _nameController.text.trim(),
          briefingText: _briefingTextController.text.trim().isEmpty
              ? null
              : _briefingTextController.text.trim(),
          briefingImageUrl: _briefingImagePath,
          clues: {
            'STARTX': Clue(
              code: 'STARTX',
              name: 'Startpunkt',
              type: 'text',
              content: 'Willkommen zur Mission! Der erste Hinweis lautet FINALE.',
              nextClueCode: 'FINALE',
            ),
            'FINALE': Clue(
              code: 'FINALE',
              name: 'Das Ziel',
              type: 'text',
              content: 'Herzlichen Glückwunsch! Du hast das Ziel erreicht.',
              isFinalClue: true,
            ),
          },
        );
        allHunts.add(updatedHunt);
      } else {
        // Update existing hunt
        updatedHunt = Hunt(
          name: _nameController.text.trim(),
          briefingText: _briefingTextController.text.trim().isEmpty
              ? null
              : _briefingTextController.text.trim(),
          briefingImageUrl: _briefingImagePath,
          // Keep existing data
          clues: widget.hunt!.clues,
          items: widget.hunt!.items,
          startingItemIds: widget.hunt!.startingItemIds,
          geofenceTriggers: widget.hunt!.geofenceTriggers,
          clueOrder: widget.hunt!.clueOrder,
          allowRiddleSkips: widget.hunt!.allowRiddleSkips,
          primaryColorHex: widget.hunt!.primaryColorHex,
          fontFamily: widget.hunt!.fontFamily,
          targetTimeInMinutes: widget.hunt!.targetTimeInMinutes,
        );

        final index = allHunts.indexWhere((h) => h.name == widget.hunt!.name);
        if (index != -1) {
          allHunts[index] = updatedHunt;
        }
      }

      await _huntRepository.saveHunts(allHunts);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mission "${updatedHunt.name}" gespeichert.'),
            backgroundColor: Colors.green,
          ),
        );
        widget.onHuntSaved(); // Notify parent to refresh
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No AppBar here, as it's part of the parent dashboard
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Basis-Einstellungen', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name der Mission',
                hintText: 'z.B. Schatzsuche im Park',
              ),
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) {
                  return 'Der Name darf nicht leer sein.';
                }
                if (widget.existingHuntNames.any((element) =>
                    element.toLowerCase() == name.toLowerCase() &&
                    name.toLowerCase() != widget.hunt?.name.toLowerCase())) {
                  return 'Eine Mission mit diesem Namen existiert bereits.';
                }
                return null;
              },
            ),
            const Divider(height: 40),
            Text('Optionales Missions-Briefing', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _briefingTextController,
              decoration: const InputDecoration(
                labelText: 'Story-Einleitung',
                hintText: 'Agent 00Sven, Ihre Mission...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade700),
                borderRadius: BorderRadius.circular(8),
                image: _briefingImagePath != null
                    ? DecorationImage(
                        image: FileImage(File(_briefingImagePath!.replaceFirst('file://', ''))),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _briefingImagePath == null
                  ? const Center(child: Text('Kein Briefing-Bild'))
                  : null,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _handleImageSelection(_pickImageFromCamera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamera'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _handleImageSelection(_pickImageFromGallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galerie'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _handleImageSelection(_generateAiImage),
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: const Text('KI-Bild'),
                ),
                if (_briefingImagePath != null)
                  TextButton.icon(
                    onPressed: () => setState(() => _briefingImagePath = null),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Entfernen'),
                    style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                  )
              ],
            ),
             const SizedBox(height: 32),
             ElevatedButton.icon(
                onPressed: _saveHunt,
                icon: const Icon(Icons.save),
                label: const Text('Mission speichern'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  textStyle: const TextStyle(fontSize: 16)
                ),
              ),
          ],
        ),
      ),
    );
  }
}
