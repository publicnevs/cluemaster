import 'dart:io';
import 'dart:convert';
import 'package:clue_master/data/models/library_component.dart';
import 'package:clue_master/features/admin/widgets/add_to_library_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';
import 'package:clue_master/core/services/ai_service.dart';
import 'package:clue_master/core/services/ai_prompt_library.dart';
import 'package:clue_master/features/admin/widgets/ai_image_generator_dialog.dart';

import '../../data/models/item.dart';

class AdminItemEditorScreen extends StatefulWidget {
  final Item? existingItem;
  final List<String> existingItemIds;
  final Function(Item) onSave;

  const AdminItemEditorScreen({
    super.key,
    this.existingItem,
    required this.existingItemIds,
    required this.onSave,
  });

  @override
  State<AdminItemEditorScreen> createState() => _AdminItemEditorScreenState();
}

class _AdminItemEditorScreenState extends State<AdminItemEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  final _uuid = const Uuid();
  final _aiService = AiService();

  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();
  bool _isRecorderInitialized = false;
  bool _isRecording = false;

  late TextEditingController _idController;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _examineTextController;
  late TextEditingController _contentController;
  late ItemContentType _selectedContentType;
  late bool _isDefaultStartingItem;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    _initializeRecorder();
    final item = widget.existingItem;
    _idController = TextEditingController(text: item?.id ?? '');
    _nameController = TextEditingController(text: item?.name ?? '');
    _descriptionController = TextEditingController(text: item?.description ?? '');
    _examineTextController = TextEditingController(text: item?.examineText ?? '');
    _contentController = TextEditingController(text: item?.content ?? '');
    _selectedContentType = item?.contentType == ItemContentType.text ? ItemContentType.image : item?.contentType ?? ItemContentType.image;
    _isDefaultStartingItem = item?.isDefaultStartingItem ?? false;
  }

  Future<void> _initializeRecorder() async {
    await _audioRecorder.openRecorder();
    setState(() {
      _isRecorderInitialized = true;
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _examineTextController.dispose();
    _contentController.dispose();
    _audioRecorder.closeRecorder();
    super.dispose();
  }

  Future<void> _pickMedia(ImageSource source) async {
    XFile? mediaFile;
    if (_selectedContentType == ItemContentType.image) {
      mediaFile = await _imagePicker.pickImage(source: source, imageQuality: 80);
    } else if (_selectedContentType == ItemContentType.video) {
      mediaFile = await _imagePicker.pickVideo(source: source);
    }
    if (mediaFile != null) {
      await _saveMediaFile(mediaFile.path, mediaFile.name);
    }
  }

  Future<void> _toggleRecording() async {
    if (!_isRecorderInitialized) return;

    if (_audioRecorder.isRecording) {
      final pathValue = await _audioRecorder.stopRecorder();
      if (pathValue != null) {
        await _saveMediaFile(pathValue, 'audio_aufnahme_item.m4a');
      }
      if (mounted) setState(() => _isRecording = false);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = path.join(dir.path, '${_uuid.v4()}.m4a');
      await _audioRecorder.startRecorder(toFile: filePath, codec: Codec.aacMP4);
      if (mounted) setState(() => _isRecording = true);
    }
  }

  Future<void> _saveMediaFile(String originalPath, String originalName) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$originalName';
    final newPath = path.join(dir.path, fileName);
    await File(originalPath).copy(newPath);
    if (mounted) {
      setState(() {
        _contentController.text = 'file://$newPath';
      });
    }
  }

  Future<void> _handleGenerateAiImageForItem() async {
    final imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AiImageGeneratorDialog(aiService: _aiService),
        fullscreenDialog: true,
      ),
    );
    if (imagePath != null && mounted) {
      final newPath = 'file://$imagePath';
      setState(() {
        _contentController.text = newPath;
      });
    }
  }

  Future<void> _handleGenerateAiDescriptionForItem() async {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('KI generiert Beschreibung...'),
          ],
        ),
        duration: Duration(days: 1),
      ),
    );

    try {
      final currentDescription = _descriptionController.text.trim();
      final effectiveArchetype = AiPromptLibrary.defaultArchetype;
      final effectiveAgeGroup = AiPromptLibrary.defaultAgeGroup;
      final effectiveModifiers = <String>[];

      final systemPrompt = AiPromptLibrary.generatePlainTextSystemPrompt(
        archetype: effectiveArchetype,
        ageGroup: effectiveAgeGroup,
        selectedModifiers: effectiveModifiers,
      );

      if (systemPrompt == null) {
        throw Exception('Fehler beim Generieren des System-Prompts.');
      }

      final generatedRawDescription = await _aiService.generateMissionWithAi(
        currentDescription.isEmpty ? "Generiere eine sehr kurze, ein bis zwei Sätze lange Beschreibung für ein Item." : "Generiere eine sehr kurze, ein bis zwei Sätze lange Beschreibung für ein Item basierend auf: $currentDescription",
        systemPrompt: systemPrompt,
        aiLanguage: null,
      );

      if (generatedRawDescription != null && generatedRawDescription.isNotEmpty && mounted) {
        String finalDescription = generatedRawDescription;
        try {
          final jsonResponse = jsonDecode(generatedRawDescription);
          if (jsonResponse is Map && jsonResponse.containsKey('description')) {
            finalDescription = jsonResponse['description'] as String;
          } else if (jsonResponse is Map && jsonResponse.containsKey('content')) {
            finalDescription = jsonResponse['content'] as String;
          }
        } catch (e) {
          debugPrint('Warning: Could not parse AI generated item description as JSON. Using raw text. Error: $e');
        }
        setState(() {
          _descriptionController.text = finalDescription;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler bei KI-Generierung: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      }
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newItem = Item(
        id: _idController.text.trim(),
        name: _nameController.text.trim(),
        thumbnailPath: _selectedContentType == ItemContentType.image && _contentController.text.isNotEmpty
            ? _contentController.text.trim()
            : 'assets/items/placeholder.png',
        contentType: _selectedContentType,
        content: _contentController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        examineText: _examineTextController.text.trim().isEmpty
            ? null
            : _examineTextController.text.trim(),
        isDefaultStartingItem: _isDefaultStartingItem,
      );

      widget.onSave(newItem);
      Navigator.of(context).pop();
    }
  }

  Future<void> _addToLibrary() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte fülle alle Pflichtfelder aus.'), backgroundColor: Colors.orange),
      );
      return;
    }
    final currentItem = Item(
      id: _idController.text.trim(),
      name: _nameController.text.trim(),
      thumbnailPath: 'assets/items/placeholder.png',
      contentType: _selectedContentType,
      content: _contentController.text.trim(),
      description: _descriptionController.text.trim(),
      examineText: _examineTextController.text.trim(),
      isDefaultStartingItem: _isDefaultStartingItem,
    );

    final success = await showDialog<bool>(
      context: context,
      builder: (_) => AddToLibraryDialog(
        type: LibraryComponentType.item,
        componentData: currentItem.toJson(),
        initialDisplayName: currentItem.name,
      ),
    );

    if (success == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item erfolgreich zur Bibliothek hinzugefügt!'), backgroundColor: Colors.green),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Item bearbeiten' : 'Neues Item'),
        actions: [
          IconButton(
            icon: const Icon(Icons.library_add_outlined),
            tooltip: 'Zur Bibliothek hinzufügen',
            onPressed: _addToLibrary,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: 'Speichern',
            onPressed: _submitForm,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _idController,
                decoration: const InputDecoration(
                  labelText: 'Eindeutige ID',
                  hintText: 'z.B. schluessel_rot (keine Leerzeichen)',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Die ID darf nicht leer sein.';
                  }
                  if (value.contains(' ')) {
                    return 'Die ID darf keine Leerzeichen enthalten.';
                  }
                  if (!_isEditing && widget.existingItemIds.contains(value.trim())) {
                    return 'Diese ID wird bereits verwendet.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Anzeigename',
                  hintText: 'z.B. Roter Schlüssel',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Der Name darf nicht leer sein.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text('Inhalt & Aussehen',
                  style: Theme.of(context).textTheme.titleLarge),
              const Divider(),
              const SizedBox(height: 16),
              DropdownButtonFormField<ItemContentType>(
                value: _selectedContentType,
                items: const [
                  DropdownMenuItem(value: ItemContentType.image, child: Text('Bild')),
                  DropdownMenuItem(value: ItemContentType.audio, child: Text('Audio')),
                  DropdownMenuItem(value: ItemContentType.video, child: Text('Video')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedContentType = value;
                      _contentController.clear();
                    });
                  }
                },
                decoration: const InputDecoration(labelText: 'Typ des Inhalts'),
              ),
              const SizedBox(height: 16),
              _buildMediaContentField(widget.existingItem?.itemCategory ?? ItemCategory.REGULAR),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Beschreibung (Flavor Text)',
                  hintText: 'z.B. Ein alter, rostiger Schlüssel.',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.auto_awesome),
                label: const Text('KI-Beschreibung generieren'),
                onPressed: _handleGenerateAiDescriptionForItem,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _examineTextController,
                decoration: const InputDecoration(
                  labelText: '"Untersuchen"-Text (optionaler Hinweis)',
                  hintText:
                      'z.B. Bei genauerer Betrachtung siehst du die Gravur "Keller".',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Standardmäßig Start-Item'),
                subtitle: const Text('Wird neuen Missionen automatisch als Start-Item hinzugefügt.'),
                value: _isDefaultStartingItem,
                onChanged: (value) {
                  setState(() {
                    _isDefaultStartingItem = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
    );
  }

    Widget _buildMediaContentField(ItemCategory itemCategory) {
    final bool isInteractive = itemCategory == ItemCategory.INTERACTIVE;

    switch (_selectedContentType) {
      case ItemContentType.text:
        return TextFormField(
          controller: _contentController,
          decoration: const InputDecoration(labelText: 'Inhalt (Text)'),
          maxLines: 4,
          readOnly: isInteractive, // Disable if interactive
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Inhalt erforderlich' : null,
        );
      case ItemContentType.image:
      case ItemContentType.video:
        return Column(
          children: [
            // Display image preview if path exists
            if (_contentController.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: SizedBox(
                  height: 150, // Fixed height for preview
                  child: _contentController.text.startsWith('file://')
                      ? Image.file(File(_contentController.text.replaceFirst('file://', '')), fit: BoxFit.contain)
                      : Image.asset(_contentController.text, fit: BoxFit.contain),
                ),
              ),
            TextFormField(
              controller: _contentController,
              readOnly: true, // This is already read-only
              decoration: InputDecoration(labelText: 'Dateipfad (${_selectedContentType.name})'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              Expanded(
                child: ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library, size: 18),
                    label: const Text('Galerie', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8)),
                    onPressed: isInteractive ? null : () => _pickMedia(ImageSource.gallery)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: const Text('Kamera', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8)),
                    onPressed: isInteractive ? null : () => _pickMedia(ImageSource.camera)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('KI-Bild', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8)),
                    onPressed: isInteractive ? null : _handleGenerateAiImageForItem)),
            ]),
          ],
        );
      case ItemContentType.audio:
        return Column(
          children: [
            TextFormField(
              controller: _contentController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Dateipfad (audio)'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: Icon(_isRecording ? Icons.stop : Icons.mic),
              label: Text(_isRecording ? 'Stopp' : 'Aufnehmen'),
              onPressed: isInteractive ? null : _toggleRecording, // Disable if interactive
              style: ElevatedButton.styleFrom(
                  backgroundColor: _isRecording ? Colors.red : null),
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

