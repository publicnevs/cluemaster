// lib/features/admin/widgets/clue_content_section.dart

import 'package:clue_master/features/admin/state/clue_editor_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';
import 'dart:async';
import 'dart:io';
import 'dart:convert';

class ClueContentSection extends StatefulWidget {
  final ClueEditorModel model;
  final bool isRecording;
  final Function(String, {ImageSource? source}) onPickMedia;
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
  late final TextEditingController _hint1Controller;
  late final TextEditingController _hint2Controller;
  late final TextEditingController _solutionController;
  late final TextEditingController _scannerIntroController;
  Timer? _debounce;
  VideoPlayerController? _videoController;
  List<String> _backgroundAudioAssets = [];
  final _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadBackgroundAudioAssets();
    final clue = widget.model.clue;
    _contentController = TextEditingController(text: clue.content);
    _descriptionController = TextEditingController(text: clue.description ?? '');
    _hint1Controller = TextEditingController(text: clue.help.hint1 ?? '');
    _hint2Controller = TextEditingController(text: clue.help.hint2 ?? '');
    _solutionController = TextEditingController(text: clue.help.solution ?? '');
    _scannerIntroController = TextEditingController(text: clue.magicalScanner?.introText ?? '');

    _contentController.addListener(_updateModelWithDebounce);
    _descriptionController.addListener(_updateModelWithDebounce);
    _hint1Controller.addListener(_updateHelpWithDebounce);
    _hint2Controller.addListener(_updateHelpWithDebounce);
    _solutionController.addListener(_updateHelpWithDebounce);
    _scannerIntroController.addListener(_updateScannerIntroWithDebounce);

    _initializeVideoController(clue.content);
  }

  @override
  void didUpdateWidget(ClueContentSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final clue = widget.model.clue;

    // Update content controller
    final modelContent = clue.content ?? '';
    if (modelContent != _contentController.text) {
      _updateControllerText(_contentController, modelContent);
      _initializeVideoController(modelContent);
    }

    // Update description controller
    final modelDescription = clue.description ?? '';
    if (modelDescription != _descriptionController.text) {
      _updateControllerText(_descriptionController, modelDescription);
    }

    // Update help controllers
    if ((clue.help.hint1 ?? '') != _hint1Controller.text) {
      _updateControllerText(_hint1Controller, clue.help.hint1 ?? '');
    }
    if ((clue.help.hint2 ?? '') != _hint2Controller.text) {
      _updateControllerText(_hint2Controller, clue.help.hint2 ?? '');
    }
    if ((clue.help.solution ?? '') != _solutionController.text) {
      _updateControllerText(_solutionController, clue.help.solution ?? '');
    }
    if ((clue.magicalScanner?.introText ?? '') != _scannerIntroController.text) {
      _updateControllerText(_scannerIntroController, clue.magicalScanner?.introText ?? '');
    }
  }

  Future<void> _loadBackgroundAudioAssets() async {
    try {
      // We can't use DefaultAssetBundle.of(context) in initState, so we use the rootBundle.
      final manifestContent = await rootBundle.loadString('AssetManifest.json');
      final Map<String, dynamic> manifestMap = json.decode(manifestContent);
      final audioPaths = manifestMap.keys
          .where((String key) => key.startsWith('assets/audiobg/') && key.endsWith('.mp3'))
          .toList();
      if (mounted) {
        setState(() {
          _backgroundAudioAssets = audioPaths;
        });
      }
    } catch (e) {
      debugPrint('Error loading audio assets: $e');
    }
  }

  void _updateControllerText(TextEditingController controller, String newText) {
    final currentSelection = controller.selection;
    controller.text = newText;
    if (currentSelection.baseOffset <= newText.length) {
      controller.selection = currentSelection;
    }
  }

  Future<void> _initializeVideoController(String path) async {
    if (widget.model.clue.type != 'video' || !path.startsWith('file://')) {
      _videoController?.dispose();
      _videoController = null;
      return;
    }

    if (_videoController != null && _videoController!.dataSource == path) return;

    await _videoController?.dispose();
    final file = File(path.replaceFirst('file://', ''));
    if (!await file.exists()) {
      setState(() => _videoController = null);
      return;
    }

    _videoController = VideoPlayerController.file(file)
      ..initialize().then((_) {
        if (mounted) setState(() {});
      });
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

  void _updateScannerIntroWithDebounce() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        final currentScanner = widget.model.clue.magicalScanner ?? const MagicalScanner();
        widget.model.updateContent(
          magicalScanner: currentScanner.copyWith(
            introText: _scannerIntroController.text.isNotEmpty ? _scannerIntroController.text : null,
          ),
        );
      }
    });
  }

  void _updateHelpWithDebounce() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        final newHelp = Help(
          hint1: _hint1Controller.text.isNotEmpty ? _hint1Controller.text : null,
          hint2: _hint2Controller.text.isNotEmpty ? _hint2Controller.text : null,
          solution: _solutionController.text.isNotEmpty ? _solutionController.text : null,
        );
        widget.model.updateRiddleData({'help': newHelp});
      }
    });
  }

  @override
  void dispose() {
    _contentController.removeListener(_updateModelWithDebounce);
    _descriptionController.removeListener(_updateModelWithDebounce);
    _hint1Controller.removeListener(_updateHelpWithDebounce);
    _hint2Controller.removeListener(_updateHelpWithDebounce);
    _solutionController.removeListener(_updateHelpWithDebounce);
    _scannerIntroController.removeListener(_updateScannerIntroWithDebounce);
    _contentController.dispose();
    _descriptionController.dispose();
    _hint1Controller.dispose();
    _hint2Controller.dispose();
    _solutionController.dispose();
    _scannerIntroController.dispose();
    _debounce?.cancel();
    _videoController?.dispose();
    _audioPlayer.dispose();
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
            DropdownMenuItem(value: 'riddle', child: Text('Rätsel')), // Added Rätsel option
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
        _buildHintFields(context),
        const Divider(height: 40, thickness: 1),
        _buildRequiredItemDropdown(widget.model, widget.allItems),
        const Divider(height: 40, thickness: 1),
        _buildAudioSettings(context),
      ],
    );
  }

  Widget _buildMediaContentField(BuildContext context) {
    final clue = widget.model.clue;
    final hasContent = clue.content.isNotEmpty;
    final isDesktop = !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

    return Column(
      children: [
        if (clue.type == 'text') ...[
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
        ] else if (clue.type == 'photo_task') ...[
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Aufgabenstellung für den Spieler'),
            minLines: 3,
            maxLines: 10,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Aufgabenstellung erforderlich' : null,
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: const Text('KI-Aufgabenstellung generieren'),
            onPressed: widget.onGenerateAiDescription,
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: clue.shareOptions?.shareText,
            decoration: const InputDecoration(labelText: 'Teilen-Text (optional)'),
            onChanged: (value) {
              widget.model.updateContent(
                shareOptions: clue.shareOptions?.copyWith(shareText: value) ?? ShareOptions(method: 'default', shareText: value),
              );
            },
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: clue.shareOptions?.recipient,
            decoration: const InputDecoration(labelText: 'Empfänger (optional, z.B. WhatsApp-Nummer)'),
            onChanged: (value) {
              widget.model.updateContent(
                shareOptions: clue.shareOptions?.copyWith(recipient: value) ?? ShareOptions(method: 'default', shareText: clue.shareOptions?.shareText ?? ''),
              );
            },
          ),
        ] else if (clue.type == 'magical_scanner') ...[
          TextFormField(
            controller: _scannerIntroController,
            decoration: const InputDecoration(labelText: 'Intro-Text (optional)'),
            minLines: 3,
            maxLines: 10,
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: const Text('KI-Intro generieren'),
            onPressed: () async {
              // This is a simplified version. A real implementation would
              // likely involve a service call and state management.
              // For now, we'll just simulate an AI response.
              const aiResponse = 'Ein mysteriöses Signal wurde entdeckt. Benutze den Scanner, um die Quelle zu finden.';
              _scannerIntroController.text = aiResponse;
            },
          ),
          const Divider(height: 32),
          // Anstatt eines veränderbaren Textfeldes, zeige einen statischen Hinweis an
          const Text(
            'Das Video-Asset ist fest hinterlegt als\nassets/images/magical_scanner.mp4',
            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: clue.magicalScanner?.scanTimeS.toString(),
            decoration: const InputDecoration(labelText: 'Scan-Zeit (Sekunden)'),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final currentScanner = clue.magicalScanner ?? const MagicalScanner();
              widget.model.updateContent(magicalScanner: currentScanner.copyWith(scanTimeS: int.tryParse(value)));
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: clue.magicalScanner?.movementSensitivity ?? 'medium',
            items: const [
              DropdownMenuItem(value: 'low', child: Text('Niedrig')),
              DropdownMenuItem(value: 'medium', child: Text('Mittel')),
              DropdownMenuItem(value: 'high', child: Text('Hoch')),
            ],
            onChanged: (value) {
              final currentScanner = clue.magicalScanner ?? const MagicalScanner();
              widget.model.updateContent(magicalScanner: currentScanner.copyWith(movementSensitivity: value));
            },
            decoration: const InputDecoration(labelText: 'Bewegungsempfindlichkeit'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: clue.magicalScanner?.inventoryItem,
            items: [
              const DropdownMenuItem(value: null, child: Text('Keine Belohnung')),
              ...widget.allItems.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))),
            ],
            onChanged: (value) {
               final currentScanner = clue.magicalScanner ?? const MagicalScanner();
               widget.model.updateContent(
                magicalScanner: currentScanner.copyWith(inventoryItem: value)
              );
            },
            decoration: const InputDecoration(labelText: 'Belohnungs-Item (optional)'),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            title: const Text('Tippen zum Pausieren erlauben'),
            value: clue.magicalScanner?.tapToPause ?? true,
            onChanged: (value) {
              final currentScanner = clue.magicalScanner ?? const MagicalScanner();
              widget.model.updateContent(magicalScanner: currentScanner.copyWith(tapToPause: value));
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(height: 32),
          TextFormField(
            initialValue: clue.magicalScanner?.timeoutS?.toString(),
            decoration: const InputDecoration(labelText: 'Timeout (Sekunden, optional)'),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final currentScanner = clue.magicalScanner ?? const MagicalScanner();
              widget.model.updateContent(magicalScanner: currentScanner.copyWith(timeoutS: int.tryParse(value)));
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: clue.magicalScanner?.rewardText,
            decoration: const InputDecoration(labelText: 'Belohnungstext (optional)'),
            onChanged: (value) {
              final currentScanner = clue.magicalScanner ?? const MagicalScanner();
              widget.model.updateContent(magicalScanner: currentScanner.copyWith(rewardText: value));
            },
          ),
        ] else ...[
          if (hasContent) ...[
            _buildMediaPreview(clue),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: _contentController,
            readOnly: true,
            decoration: InputDecoration(
              labelText: 'Dateipfad (${clue.type})',
              hintText: 'Wähle eine Datei aus',
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            runSpacing: 4.0,
            alignment: WrapAlignment.center,
            children: [
              if (isDesktop)
                ElevatedButton.icon(
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Datei auswählen'),
                  onPressed: () => widget.onPickMedia(clue.type),
                )
              else if (clue.type == 'image' || clue.type == 'video') ...[
                ElevatedButton.icon(icon: const Icon(Icons.photo_library), label: const Text('Galerie'), onPressed: () => widget.onPickMedia(clue.type, source: ImageSource.gallery)),
                ElevatedButton.icon(icon: const Icon(Icons.camera_alt), label: const Text('Kamera'), onPressed: () => widget.onPickMedia(clue.type, source: ImageSource.camera)),
              ],
              if (clue.type == 'image')
                ElevatedButton.icon(
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('KI-Bild'),
                  onPressed: widget.onGenerateAiImage,
                ),
              if (clue.type == 'audio' && !isDesktop)
                ElevatedButton.icon(
                  icon: Icon(widget.isRecording ? Icons.stop : Icons.mic),
                  label: Text(widget.isRecording ? 'Stopp' : 'Aufnehmen'),
                  onPressed: widget.onToggleRecording,
                  style: ElevatedButton.styleFrom(backgroundColor: widget.isRecording ? Colors.red : null),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (clue.type == 'audio' || clue.type == 'video')
            Column(
              children: [
                CheckboxListTile(
                  title: const Text('Medien automatisch abspielen'),
                  value: clue.autostartMedia,
                  onChanged: (value) {
                    widget.model.updateContent(autostartMedia: value ?? false);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                CheckboxListTile(
                  title: const Text('Endlosschleife'),
                  value: clue.mediaOptions.loop,
                  onChanged: (value) {
                    widget.model.updateContent(mediaOptions: MediaOptions(loop: value ?? false, hideControls: clue.mediaOptions.hideControls));
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                CheckboxListTile(
                  title: const Text('Steuerelemente ausblenden'),
                  value: clue.mediaOptions.hideControls,
                  onChanged: (value) {
                    widget.model.updateContent(mediaOptions: MediaOptions(loop: clue.mediaOptions.loop, hideControls: value ?? false));
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          const SizedBox(height: 8),
          if (clue.type == 'image') _buildImageEffectField(),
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

  Widget _buildHintFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 40, thickness: 1),
        Text('Gestaffelte Hilfe', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        TextFormField(
          controller: _hint1Controller,
          decoration: const InputDecoration(labelText: '1. Hilfe'),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _hint2Controller,
          decoration: const InputDecoration(labelText: '2. Hilfe'),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _solutionController,
          decoration: const InputDecoration(labelText: 'Lösung'),
        ),
      ],
    );
  }

  Widget _buildMediaPreview(Clue clue) {
    final path = clue.content;
    Widget preview;

    switch (clue.type) {
      case 'image':
        preview = path.startsWith('file://')
            ? Image.file(File(path.replaceFirst('file://', '')), fit: BoxFit.cover)
            : Image.asset(path, fit: BoxFit.cover);
        break;
      case 'video':
        if (_videoController != null && _videoController!.value.isInitialized) {
          preview = AspectRatio(
            aspectRatio: _videoController!.value.aspectRatio,
            child: VideoPlayer(_videoController!),
          );
        } else {
          preview = const Center(child: CircularProgressIndicator());
        }
        break;
      case 'audio':
        preview = const Icon(Icons.audiotrack, size: 80, color: Colors.white54);
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: preview,
      ),
    );
  }

  Widget _buildImageEffectField() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: DropdownButtonFormField<ImageEffect>(
        value: widget.model.clue.imageEffect,
        items: const [
          DropdownMenuItem(value: ImageEffect.none, child: Text('Kein Effekt')),
          DropdownMenuItem(value: ImageEffect.invertColors, child: Text('Farben invertieren')),
          DropdownMenuItem(value: ImageEffect.blackAndWhite, child: Text('Schwarz-Weiß')),
          DropdownMenuItem(value: ImageEffect.timeTrigger, child: Text('Zeit-Trigger')),
          DropdownMenuItem(value: ImageEffect.mosaic, child: Text('Mosaik / Verpixelt')),
          DropdownMenuItem(value: ImageEffect.puzzle, child: Text('Puzzle (9 Teile)')),
          DropdownMenuItem(value: ImageEffect.polaroid, child: Text('Polaroid-Effekt')),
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

  Widget _buildAudioSettings(BuildContext context) {
    final clue = widget.model.clue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hintergrund-Audio', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        if (clue.audioContentPath != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.volume_off),
              label: const Text('Audio entfernen'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () {
                widget.model.updateContent(audioContentPath: null);
              },
            ),
          ),
        ..._backgroundAudioAssets.map((path) {
          return ListTile(
            title: Text(path.split('/').last),
            leading: Radio<String?>(
              value: path,
              groupValue: clue.audioContentPath,
              onChanged: (String? value) {
                widget.model.updateContent(audioContentPath: value);
              },
            ),
            trailing: IconButton(
              icon: Icon(_audioPlayer.playing && _audioPlayer.audioSource?.toString().contains(path) == true
                  ? Icons.stop
                  : Icons.play_arrow),
              onPressed: () async {
                if (_audioPlayer.playing && _audioPlayer.audioSource?.toString().contains(path) == true) {
                  await _audioPlayer.stop();
                } else {
                  try {
                    await _audioPlayer.setAsset(path);
                    _audioPlayer.play();
                  } catch (e) {
                    debugPrint("Error playing audio: $e");
                  }
                }
                setState(() {});
              },
            ),
          );
        }),
        ListTile(
          title: const Text('Kein Audio'),
          leading: Radio<String?>(
            value: null,
            groupValue: clue.audioContentPath,
            onChanged: (String? value) {
              widget.model.updateContent(audioContentPath: value);
            },
          ),
        ),
        if (clue.audioContentPath != null) ...[
          const SizedBox(height: 16),
          Slider(
            value: clue.audioVolume,
            onChanged: (value) {
              widget.model.updateContent(audioVolume: value);
            },
            label: '${(clue.audioVolume * 100).toInt()}%',
            divisions: 10,
          ),
          CheckboxListTile(
            title: const Text('Endlosschleife'),
            value: clue.audioLoop,
            onChanged: (value) {
              widget.model.updateContent(audioLoop: value ?? false);
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            title: const Text('App-Sounds für diese Station deaktivieren'),
            value: clue.disableAppSounds,
            onChanged: (value) {
              widget.model.updateContent(disableAppSounds: value ?? false);
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ],
    );
  }

  Widget _buildRequiredItemDropdown(ClueEditorModel model, List<Item> allItems) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Benötigtes Item:',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: model.clue.requiredItemId,
          items: [
            const DropdownMenuItem(value: null, child: Text('Kein Item benötigt')),
            ...allItems.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))),
          ],
          onChanged: (value) {
            model.updateLogicData({'requiredItemId': value});
          },
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }
}
