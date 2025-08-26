// lib/features/admin/widgets/clue_content_section.dart

import 'package:clue_master/features/admin/state/clue_editor_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/clue.dart';
import 'dart:async';

class ClueContentSection extends StatelessWidget {
  final ClueEditorModel model;
  final bool isRecording;
  final Function(ImageSource, String) onPickMedia;
  final VoidCallback onToggleRecording;
  // NEU: Der fehlende Parameter
  final VoidCallback onGenerateAiImage;
  final VoidCallback onGenerateAiText;
  final VoidCallback onGenerateAiDescription;

  const ClueContentSection({
    super.key,
    required this.model,
    required this.isRecording,
    required this.onPickMedia,
    required this.onToggleRecording,
    // NEU: Im Konstruktor hinzugefügt
    required this.onGenerateAiImage,
    required this.onGenerateAiText,
    required this.onGenerateAiDescription,
  });

  @override
  Widget build(BuildContext context) {
    final contentController = TextEditingController(text: model.clue.content);
    contentController.selection = TextSelection.fromPosition(TextPosition(offset: contentController.text.length));
    
    final descriptionController = TextEditingController(text: model.clue.description ?? '');
    descriptionController.selection = TextSelection.fromPosition(TextPosition(offset: descriptionController.text.length));

    Timer? debounce;
    void updateModelWithDebounce() {
      if (debounce?.isActive ?? false) debounce!.cancel();
      debounce = Timer(const Duration(milliseconds: 400), () {
        model.updateContent(
          content: contentController.text,
          description: descriptionController.text,
        );
      });
    }
    
    contentController.addListener(updateModelWithDebounce);
    descriptionController.addListener(updateModelWithDebounce);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: model.clue.type,
          items: const [
            DropdownMenuItem(value: 'text', child: Text('Text')),
            DropdownMenuItem(value: 'image', child: Text('Bild')),
            DropdownMenuItem(value: 'audio', child: Text('Audio')),
            DropdownMenuItem(value: 'video', child: Text('Video')),
          ],
          onChanged: (value) {
            if (value != null) {
              model.updateContent(type: value, content: '');
            }
          },
          decoration: const InputDecoration(labelText: 'Typ des Inhalts'),
        ),
        const SizedBox(height: 8),
        _buildMediaContentField(context, contentController, descriptionController),
      ],
    );
  }

  Widget _buildMediaContentField(BuildContext context, TextEditingController contentController, TextEditingController descriptionController) {
    return Column(
      children: [
        if (model.clue.type == 'text') ...[
          TextFormField(
            controller: contentController,
            decoration: const InputDecoration(labelText: 'Inhalt (Text)'),
            maxLines: 10, // Changed from 3 to 10
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Inhalt erforderlich' : null,
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon( // Added AI Text Button
            icon: const Icon(Icons.auto_awesome),
            label: const Text('KI-Text generieren'),
            onPressed: onGenerateAiText,
          ),
          const SizedBox(height: 8),
          _buildTextEffectField(),
          TextFormField(
            controller: descriptionController,
            decoration: const InputDecoration(labelText: 'Beschreibung (optional)'),
            maxLines: 4, // Changed from default to 4
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon( // Added AI Description Button
            icon: const Icon(Icons.auto_awesome),
            label: const Text('KI-Beschreibung generieren'),
            onPressed: onGenerateAiDescription,
          ),
        ] else ...[
          TextFormField(
            controller: contentController,
            readOnly: true,
            decoration: InputDecoration(labelText: 'Dateipfad (${model.clue.type})'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            runSpacing: 4.0,
            alignment: WrapAlignment.center,
            children: [
              if (model.clue.type == 'image' || model.clue.type == 'video') ...[
                ElevatedButton.icon(icon: const Icon(Icons.photo_library), label: const Text('Galerie'), onPressed: () => onPickMedia(ImageSource.gallery, model.clue.type)),
                ElevatedButton.icon(icon: const Icon(Icons.camera_alt), label: const Text('Kamera'), onPressed: () => onPickMedia(ImageSource.camera, model.clue.type)),
              ],
              // NEU: Der KI-Button für Bild-Hinweise
              if (model.clue.type == 'image')
                ElevatedButton.icon(
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('KI-Bild'),
                  onPressed: onGenerateAiImage,
                ),
              if (model.clue.type == 'audio')
                ElevatedButton.icon(
                  icon: Icon(isRecording ? Icons.stop : Icons.mic),
                  label: Text(isRecording ? 'Stopp' : 'Aufnehmen'),
                  onPressed: onToggleRecording,
                  style: ElevatedButton.styleFrom(backgroundColor: isRecording ? Colors.red : null),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (model.clue.type == 'audio' || model.clue.type == 'video')
            CheckboxListTile(
              title: const Text('Medien automatisch abspielen'),
              value: model.clue.autostartMedia,
              onChanged: (value) {
                model.updateContent(autostartMedia: value ?? false);
              },
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
          const SizedBox(height: 8),
          if (model.clue.type == 'image') _buildImageEffectField(),
          TextFormField(
            controller: descriptionController,
            decoration: const InputDecoration(labelText: 'Beschreibung (optional)'),
            maxLines: 4, // Changed from default to 4
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon( // Added AI Description Button
            icon: const Icon(Icons.auto_awesome),
            label: const Text('KI-Beschreibung generieren'),
            onPressed: onGenerateAiDescription,
          ),
        ]
      ],
    );
  }

  Widget _buildImageEffectField() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: DropdownButtonFormField<ImageEffect>(
        value: model.clue.imageEffect,
        items: const [
          DropdownMenuItem(value: ImageEffect.NONE, child: Text('Kein Effekt')),
          DropdownMenuItem(value: ImageEffect.PUZZLE, child: Text('Puzzle (9 Teile)')),
          DropdownMenuItem(value: ImageEffect.INVERT_COLORS, child: Text('Farben invertieren')),
          DropdownMenuItem(value: ImageEffect.BLACK_AND_WHITE, child: Text('Schwarz-Weiß')),
        ],
        onChanged: (value) => model.updateContent(imageEffect: value ?? ImageEffect.NONE),
        decoration: const InputDecoration(labelText: 'Optionaler Bild-Effekt'),
      ),
    );
  }

  Widget _buildTextEffectField() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: DropdownButtonFormField<TextEffect>(
        value: model.clue.textEffect,
        items: const [
          DropdownMenuItem(value: TextEffect.NONE, child: Text('Kein Effekt')),
          DropdownMenuItem(value: TextEffect.MORSE_CODE, child: Text('Morsecode')),
          DropdownMenuItem(value: TextEffect.REVERSE, child: Text('Text rückwärts')),
          DropdownMenuItem(value: TextEffect.NO_VOWELS, child: Text('Ohne Vokale')),
          DropdownMenuItem(value: TextEffect.MIRROR_WORDS, child: Text('Wörter spiegeln')),
        ],
        onChanged: (value) => model.updateContent(textEffect: value ?? TextEffect.NONE),
        decoration: const InputDecoration(labelText: 'Optionaler Text-Effekt'),
      ),
    );
  }
}