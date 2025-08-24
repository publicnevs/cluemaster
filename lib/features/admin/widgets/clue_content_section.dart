// lib/features/admin/widgets/clue_content_section.dart

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/clue.dart';

// Umgewandelt in ein StatefulWidget
class ClueContentSection extends StatefulWidget {
  // Nimmt nur noch das initiale Clue-Objekt und die Callbacks für den Media-Service entgegen
  final Clue initialClue;
  final bool isRecording;
  final Function(ImageSource, String) onPickMedia;
  final VoidCallback onToggleRecording;

  const ClueContentSection({
    super.key,
    required this.initialClue,
    required this.isRecording,
    required this.onPickMedia,
    required this.onToggleRecording,
  });

  @override
  State<ClueContentSection> createState() => ClueContentSectionState();
}

// Die neue State-Klasse
class ClueContentSectionState extends State<ClueContentSection> {
  // Eigene Controller und State-Variablen
  late String _type;
  late TextEditingController _contentController;
  late TextEditingController _descriptionController;
  late ImageEffect _imageEffect;
  late TextEffect _textEffect;

  @override
  void initState() {
    super.initState();
    // Befüllt den State aus dem initialen Clue-Objekt
    final clue = widget.initialClue;
    _type = clue.type;
    _contentController = TextEditingController(text: clue.content);
    _descriptionController = TextEditingController(text: clue.description ?? '');
    _imageEffect = clue.imageEffect;
    _textEffect = clue.textEffect;
  }

  @override
  void dispose() {
    _contentController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Öffentliche Methode, die der AdminEditorScreen aufrufen kann, um die Daten zu erhalten
  Map<String, dynamic> getUpdatedData() {
    return {
      'type': _type,
      'content': _contentController.text,
      'description': _descriptionController.text.trim(),
      'imageEffect': _imageEffect,
      'textEffect': _textEffect,
    };
  }
  
  // Setter-Methode, die vom AdminEditor aufgerufen wird, wenn ein Medienpfad gesetzt wird
  void setContentPath(String path) {
    setState(() {
      _contentController.text = path;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _type,
          items: const [
            DropdownMenuItem(value: 'text', child: Text('Text')),
            DropdownMenuItem(value: 'image', child: Text('Bild')),
            DropdownMenuItem(value: 'audio', child: Text('Audio')),
            DropdownMenuItem(value: 'video', child: Text('Video')),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _type = value;
                _contentController.clear();
              });
            }
          },
          decoration: const InputDecoration(labelText: 'Typ des Inhalts'),
        ),
        const SizedBox(height: 8),
        _buildMediaContentField(),
      ],
    );
  }

  Widget _buildMediaContentField() {
    // Diese Methode verwendet jetzt die lokalen State-Variablen
    return Column(
      children: [
        if (_type == 'text')
          ...[
            TextFormField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Inhalt (Text)'),
              maxLines: 3,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Inhalt erforderlich' : null,
            ),
            const SizedBox(height: 8),
            _buildTextEffectField(),
            TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Beschreibung (optional)')),
          ]
        else
          ...[
            TextFormField(
              controller: _contentController,
              readOnly: true,
              decoration: InputDecoration(labelText: 'Dateipfad ($_type)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              alignment: WrapAlignment.center,
              children: [
                if (_type == 'image' || _type == 'video') ...[
                  ElevatedButton.icon(icon: const Icon(Icons.photo_library), label: const Text('Galerie'), onPressed: () => widget.onPickMedia(ImageSource.gallery, _type)),
                  ElevatedButton.icon(icon: const Icon(Icons.camera_alt), label: const Text('Kamera'), onPressed: () => widget.onPickMedia(ImageSource.camera, _type)),
                ],
                if (_type == 'audio')
                  ElevatedButton.icon(
                    icon: Icon(widget.isRecording ? Icons.stop : Icons.mic),
                    label: Text(widget.isRecording ? 'Stopp' : 'Aufnehmen'),
                    onPressed: widget.onToggleRecording,
                    style: ElevatedButton.styleFrom(backgroundColor: widget.isRecording ? Colors.red : null),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (_type == 'image')
              _buildImageEffectField(),
            TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Beschreibung (optional)')),
          ]
      ],
    );
  }
  
  Widget _buildImageEffectField() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: DropdownButtonFormField<ImageEffect>(
        value: _imageEffect,
        items: const [
          DropdownMenuItem(value: ImageEffect.NONE, child: Text('Kein Effekt')),
          DropdownMenuItem(value: ImageEffect.PUZZLE, child: Text('Puzzle (9 Teile)')),
          DropdownMenuItem(value: ImageEffect.INVERT_COLORS, child: Text('Farben invertieren')),
          DropdownMenuItem(value: ImageEffect.BLACK_AND_WHITE, child: Text('Schwarz-Weiß')),
        ],
        onChanged: (value) => setState(() => _imageEffect = value ?? ImageEffect.NONE),
        decoration: const InputDecoration(labelText: 'Optionaler Bild-Effekt'),
      ),
    );
  }

  Widget _buildTextEffectField() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: DropdownButtonFormField<TextEffect>(
        value: _textEffect,
        items: const [
          DropdownMenuItem(value: TextEffect.NONE, child: Text('Kein Effekt')),
          DropdownMenuItem(value: TextEffect.MORSE_CODE, child: Text('Morsecode')),
          DropdownMenuItem(value: TextEffect.REVERSE, child: Text('Text rückwärts')),
          DropdownMenuItem(value: TextEffect.NO_VOWELS, child: Text('Ohne Vokale')),
          DropdownMenuItem(value: TextEffect.MIRROR_WORDS, child: Text('Wörter spiegeln')),
        ],
        onChanged: (value) => setState(() => _textEffect = value ?? TextEffect.NONE),
        decoration: const InputDecoration(labelText: 'Optionaler Text-Effekt'),
      ),
    );
  }
}