// lib/features/admin/widgets/clue_content_section.dart

import 'package:clue_master/features/admin/state/clue_editor_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';
import 'dart:async';

class ClueContentSection extends StatefulWidget {
  final ClueEditorModel model;
  final bool isRecording;
  final Function(ImageSource, String) onPickMedia;
  final VoidCallback onToggleRecording;
  final VoidCallback onGenerateAiImage;
  final VoidCallback onGenerateAiText;
  final VoidCallback onGenerateAiDescription;
  final List<Item> allItems;

  const ClueContentSection({
    super.key,
    required this.model,
    required this.isRecording,
    required this.onPickMedia,
    required this.onToggleRecording,
    required this.onGenerateAiImage,
    required this.onGenerateAiText,
    required this.onGenerateAiDescription,
    required this.allItems,
  });

  @override
  State<ClueContentSection> createState() => _ClueContentSectionState();
}

class _ClueContentSectionState extends State<ClueContentSection> {
  late final TextEditingController _contentController;
  late final TextEditingController _descriptionController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController(text: widget.model.clue.content);
    _descriptionController = TextEditingController(text: widget.model.clue.description ?? '');

    _contentController.addListener(_updateModelWithDebounce);
    _descriptionController.addListener(_updateModelWithDebounce);
  }

  @override
  void didUpdateWidget(ClueContentSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final modelContent = widget.model.clue.content ?? '';
    if (modelContent != _contentController.text) {
      final currentSelection = _contentController.selection;
      _contentController.text = modelContent;
      // Try to restore the cursor position
      if (currentSelection.baseOffset < modelContent.length) {
        _contentController.selection = currentSelection;
      }
    }

    final modelDescription = widget.model.clue.description ?? '';
    if (modelDescription != _descriptionController.text) {
      final currentSelection = _descriptionController.selection;
      _descriptionController.text = modelDescription;
      // Try to restore the cursor position
      if (currentSelection.baseOffset < modelDescription.length) {
        _descriptionController.selection = currentSelection;
      }
    }
  }

  void _updateModelWithDebounce() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        widget.model.updateContent(
          content: _contentController.text,
          description: _descriptionController.text,
        );
      }
    });
  }

  @override
  void dispose() {
    _contentController.removeListener(_updateModelWithDebounce);
    _descriptionController.removeListener(_updateModelWithDebounce);
    _contentController.dispose();
    _descriptionController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: widget.model.clue.type,
          items: const [
            DropdownMenuItem(value: 'text', child: Text('Text')),
            DropdownMenuItem(value: 'image', child: Text('Bild')),
            DropdownMenuItem(value: 'audio', child: Text('Audio')),
            DropdownMenuItem(value: 'video', child: Text('Video')),
            DropdownMenuItem(value: 'photo_task', child: Text('Foto-Aufgabe')),
            DropdownMenuItem(value: 'magical_scanner', child: Text('Magischer Scanner')),
          ],
          onChanged: (value) {
            if (value != null) {
              widget.model.updateContent(type: value, content: '');
            }
          },
          decoration: const InputDecoration(labelText: 'Typ des Inhalts'),
        ),
        const SizedBox(height: 8),
        _buildMediaContentField(context),
      ],
    );
  }

  Widget _buildMediaContentField(BuildContext context) {
    return Column(
      children: [
        if (widget.model.clue.type == 'text') ...[
          TextFormField(
            controller: _contentController,
            decoration: const InputDecoration(labelText: 'Inhalt (Text)'),
            minLines: 5,
            maxLines: 20,
            scrollPadding: const EdgeInsets.only(bottom: 100),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Inhalt erforderlich' : null,
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: const Text('KI-Text generieren'),
            onPressed: widget.onGenerateAiText,
          ),
          const SizedBox(height: 8),
          _buildTextEffectField(),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Beschreibung (optional)'),
            minLines: 2,
            maxLines: 10,
            scrollPadding: const EdgeInsets.only(bottom: 100),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: const Text('KI-Beschreibung generieren'),
            onPressed: widget.onGenerateAiDescription,
          ),
        ] else if (widget.model.clue.type == 'magical_scanner') ...[
          TextFormField(
            initialValue: widget.model.clue.magicalScanner?.videoAsset ?? 'assets/images/magical_scanner.mp4',
            decoration: const InputDecoration(labelText: 'Video-Asset'),
            onChanged: (value) {
              widget.model.updateContent(magicalScanner: MagicalScanner(videoAsset: value));
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: widget.model.clue.magicalScanner?.scanTimeS.toString(),
            decoration: const InputDecoration(labelText: 'Scan-Zeit (Sekunden)'),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              widget.model.updateContent(magicalScanner: MagicalScanner(videoAsset: widget.model.clue.magicalScanner!.videoAsset, scanTimeS: int.tryParse(value) ?? 10));
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: widget.model.clue.magicalScanner?.movementSensitivity ?? 'medium',
            items: const [
              DropdownMenuItem(value: 'low', child: Text('Niedrig')),
              DropdownMenuItem(value: 'medium', child: Text('Mittel')),
              DropdownMenuItem(value: 'high', child: Text('Hoch')),
            ],
            onChanged: (value) {
              widget.model.updateContent(magicalScanner: MagicalScanner(videoAsset: widget.model.clue.magicalScanner!.videoAsset, movementSensitivity: value ?? 'medium'));
            },
            decoration: const InputDecoration(labelText: 'Bewegungsempfindlichkeit'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: widget.model.clue.magicalScanner?.inventoryItem,
            items: [
              const DropdownMenuItem(value: null, child: Text('Keine Belohnung')),
              ...widget.allItems.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))),
            ],
            onChanged: (value) {
               final currentScanner = widget.model.clue.magicalScanner ?? MagicalScanner(videoAsset: 'assets/images/magical_scanner.mp4');
               widget.model.updateContent(
                magicalScanner: MagicalScanner(
                  videoAsset: currentScanner.videoAsset,
                  scanTimeS: currentScanner.scanTimeS,
                  movementSensitivity: currentScanner.movementSensitivity,
                  tapToPause: currentScanner.tapToPause,
                  videoVolume: currentScanner.videoVolume,
                  inventoryItem: value,
                ),
              );
            },
            decoration: const InputDecoration(labelText: 'Belohnungs-Item (optional)'),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            title: const Text('Tippen zum Pausieren erlauben'),
            value: widget.model.clue.magicalScanner?.tapToPause ?? true,
            onChanged: (value) {
              widget.model.updateContent(magicalScanner: MagicalScanner(videoAsset: widget.model.clue.magicalScanner!.videoAsset, tapToPause: value ?? true));
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
        ] else ...[
          TextFormField(
            controller: _contentController,
            readOnly: true,
            decoration: InputDecoration(labelText: 'Dateipfad (${widget.model.clue.type})'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            runSpacing: 4.0,
            alignment: WrapAlignment.center,
            children: [
              if (widget.model.clue.type == 'image' || widget.model.clue.type == 'video') ...[
                ElevatedButton.icon(icon: const Icon(Icons.photo_library), label: const Text('Galerie'), onPressed: () => widget.onPickMedia(ImageSource.gallery, widget.model.clue.type)),
                ElevatedButton.icon(icon: const Icon(Icons.camera_alt), label: const Text('Kamera'), onPressed: () => widget.onPickMedia(ImageSource.camera, widget.model.clue.type)),
              ],
              if (widget.model.clue.type == 'image')
                ElevatedButton.icon(
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('KI-Bild'),
                  onPressed: widget.onGenerateAiImage,
                ),
              if (widget.model.clue.type == 'audio')
                ElevatedButton.icon(
                  icon: Icon(widget.isRecording ? Icons.stop : Icons.mic),
                  label: Text(widget.isRecording ? 'Stopp' : 'Aufnehmen'),
                  onPressed: widget.onToggleRecording,
                  style: ElevatedButton.styleFrom(backgroundColor: widget.isRecording ? Colors.red : null),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.model.clue.type == 'audio' || widget.model.clue.type == 'video')
            Column(
              children: [
                CheckboxListTile(
                  title: const Text('Medien automatisch abspielen'),
                  value: widget.model.clue.autostartMedia,
                  onChanged: (value) {
                    widget.model.updateContent(autostartMedia: value ?? false);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                CheckboxListTile(
                  title: const Text('Endlosschleife'),
                  value: widget.model.clue.mediaOptions.loop,
                  onChanged: (value) {
                    widget.model.updateContent(mediaOptions: MediaOptions(loop: value ?? false, hideControls: widget.model.clue.mediaOptions.hideControls));
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                CheckboxListTile(
                  title: const Text('Steuerelemente ausblenden'),
                  value: widget.model.clue.mediaOptions.hideControls,
                  onChanged: (value) {
                    widget.model.updateContent(mediaOptions: MediaOptions(loop: widget.model.clue.mediaOptions.loop, hideControls: value ?? false));
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          const SizedBox(height: 8),
          if (widget.model.clue.type == 'image') _buildImageEffectField(),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Beschreibung (optional)'),
            minLines: 2,
            maxLines: 10,
            scrollPadding: const EdgeInsets.only(bottom: 100),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: const Text('KI-Beschreibung generieren'),
            onPressed: widget.onGenerateAiDescription,
          ),
        ]
      ],
    );
  }

  Widget _buildImageEffectField() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: DropdownButtonFormField<ImageEffect>(
        value: widget.model.clue.imageEffect,
        items: const [
          DropdownMenuItem(value: ImageEffect.none, child: Text('Kein Effekt')),
          DropdownMenuItem(value: ImageEffect.puzzle, child: Text('Puzzle (9 Teile)')),
          DropdownMenuItem(value: ImageEffect.invertColors, child: Text('Farben invertieren')),
          DropdownMenuItem(value: ImageEffect.blackAndWhite, child: Text('Schwarz-Weiß')),
          DropdownMenuItem(value: ImageEffect.blur, child: Text('Blur (Leicht)')),
          DropdownMenuItem(value: ImageEffect.blurStrong, child: Text('Blur (Stark)')),
          DropdownMenuItem(value: ImageEffect.revealMask, child: Text('Nebel/Schleier')),
          DropdownMenuItem(value: ImageEffect.fragmentation, child: Text('Fragmentierung')),
          DropdownMenuItem(value: ImageEffect.timeTrigger, child: Text('Zeit-Trigger (Polaroid)')),
          DropdownMenuItem(value: ImageEffect.mosaic, child: Text('Mosaik / Verpixelt')),
        ],
        onChanged: (value) => widget.model.updateContent(imageEffect: value ?? ImageEffect.none),
        decoration: const InputDecoration(labelText: 'Optionaler Bild-Effekt'),
      ),
    );
  }

  Widget _buildTextEffectField() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: DropdownButtonFormField<TextEffect>(
        value: widget.model.clue.textEffect,
        items: const [
          DropdownMenuItem(value: TextEffect.none, child: Text('Kein Effekt')),
          DropdownMenuItem(value: TextEffect.morseCode, child: Text('Morsecode')),
          DropdownMenuItem(value: TextEffect.reverse, child: Text('Text rückwärts')),
          DropdownMenuItem(value: TextEffect.noVowels, child: Text('Ohne Vokale')),
          DropdownMenuItem(value: TextEffect.mirrorWords, child: Text('Wörter spiegeln')),
        ],
        onChanged: (value) => widget.model.updateContent(textEffect: value ?? TextEffect.none),
        decoration: const InputDecoration(labelText: 'Optionaler Text-Effekt'),
      ),
    );
  }
}
