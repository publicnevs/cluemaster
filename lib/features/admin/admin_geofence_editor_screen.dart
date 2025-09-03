import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:clue_master/core/services/ai_service.dart';
import 'package:clue_master/core/services/ai_prompt_library.dart';
import 'package:clue_master/features/admin/services/editor_media_service.dart';
import 'package:clue_master/features/admin/widgets/ai_image_generator_dialog.dart';
import '../../data/models/hunt.dart';
import 'widgets/map_picker_screen.dart';

/// Definiert die Arten von Medien, die mit einem Geofence-Trigger verknüpft werden können.
enum GeofenceMediaType { none, image, video, audio }

/// Ein Bildschirm zum Erstellen und Bearbeiten von [GeofenceTrigger]n.
///
/// Bietet ein Formular zur Definition aller Eigenschaften eines Geofence-Triggers,
/// einschließlich Standort, Radius, Nachricht, Belohnungen und optionalen Medien.
class AdminGeofenceEditorScreen extends StatefulWidget {
  /// Ein optionaler, bereits existierender Trigger, der bearbeitet werden soll.
  final GeofenceTrigger? existingTrigger;
  /// Die aktuelle Jagd, zu der der Trigger gehört.
  final Hunt hunt;
  /// Eine Callback-Funktion, die aufgerufen wird, wenn der Trigger gespeichert wird.
  final Function(GeofenceTrigger) onSave;
  /// Eine Liste der IDs aller bereits existierenden Trigger, um Duplikate zu vermeiden.
  final List<String> existingTriggerIds;

  /// Erstellt eine Instanz von [AdminGeofenceEditorScreen].
  const AdminGeofenceEditorScreen({
    super.key,
    this.existingTrigger,
    required this.hunt,
    required this.onSave,
    required this.existingTriggerIds,
  });

  @override
  State<AdminGeofenceEditorScreen> createState() =>
      _AdminGeofenceEditorScreenState();
}

class _AdminGeofenceEditorScreenState extends State<AdminGeofenceEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();
  final _aiService = AiService();
  final _mediaService = EditorMediaService();
  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();
  bool _isRecorderInitialized = false;
  bool _isRecording = false;

  late TextEditingController _idController;
  late TextEditingController _messageController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _radiusController;
  late TextEditingController _mediaContentPathController;
  late TextEditingController _notebookEntryController;
  String? _selectedRewardItemId;
  GeofenceMediaType _selectedMediaType = GeofenceMediaType.none;
  bool _autoPlayMedia = false;
  bool _isFetchingLocation = false;

  /// Gibt `true` zurück, wenn ein bestehender Trigger bearbeitet wird.
  bool get _isEditing => widget.existingTrigger != null;

  @override
  void initState() {
    super.initState();
    _initializeRecorder();
    final trigger = widget.existingTrigger;
    _idController = TextEditingController(text: trigger?.id ?? _uuid.v4().substring(0, 8));
    _messageController = TextEditingController(text: trigger?.message ?? '');
    _latitudeController =
        TextEditingController(text: trigger?.latitude.toString() ?? '');
    _longitudeController =
        TextEditingController(text: trigger?.longitude.toString() ?? '');
    _radiusController =
        TextEditingController(text: trigger?.radius.toString() ?? '20');
    _selectedRewardItemId = trigger?.rewardItemId;
    _mediaContentPathController = TextEditingController(text: trigger?.mediaContentPath ?? '');
    _selectedMediaType = _getMediaTypeFromString(trigger?.mediaType); 
    _autoPlayMedia = trigger?.autoPlayMedia ?? false;
    _notebookEntryController = TextEditingController(text: trigger?.notebookEntry ?? '');
  }

  /// Initialisiert den Audio-Recorder.
  Future<void> _initializeRecorder() async {
    await _audioRecorder.openRecorder();
    setState(() {
      _isRecorderInitialized = true;
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _messageController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    _mediaContentPathController.dispose();
    _notebookEntryController.dispose();
    _audioRecorder.closeRecorder();
    super.dispose();
  }

  /// Konvertiert einen String in einen [GeofenceMediaType].
  GeofenceMediaType _getMediaTypeFromString(String? type) {
    if (type == null) return GeofenceMediaType.none;
    return GeofenceMediaType.values.firstWhere(
      (e) => e.toString().split('.').last == type,
      orElse: () => GeofenceMediaType.none,
    );
  }

  /// Behandelt die Auswahl von Medien aus der Galerie oder Kamera.
  Future<void> _handlePickMedia(ImageSource source, String type) async {
    final newPath = await _mediaService.pickMedia(source, type, huntName: widget.hunt.name);
    if (newPath != null) {
      setState(() {
        _mediaContentPathController.text = newPath;
      });
    }
  }

  /// Öffnet den Dialog zur Generierung eines KI-Bildes.
  Future<void> _handleGenerateAiImage() async {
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
        _mediaContentPathController.text = newPath;
      });
    }
  }

  /// Generiert eine Nachricht für den Geofence-Trigger mithilfe der KI.
  Future<void> _handleGenerateAiMessage() async {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('KI generiert Nachricht...'),
          ],
        ),
        duration: Duration(days: 1), 
      ),
    );

    try {
      final currentMessage = _messageController.text.trim();
      final effectiveArchetype = widget.hunt.archetype ?? AiPromptLibrary.defaultArchetype;
      final effectiveAgeGroup = widget.hunt.ageGroup ?? AiPromptLibrary.defaultAgeGroup;
      final effectiveModifiers = widget.hunt.selectedModifiers ?? [];

      final systemPrompt = AiPromptLibrary.generatePlainTextSystemPrompt(
        archetype: effectiveArchetype,
        ageGroup: effectiveAgeGroup,
        selectedModifiers: effectiveModifiers,
      );

      if (systemPrompt == null) {
        throw Exception('Fehler beim Generieren des System-Prompts.');
      }

      final generatedRawMessage = await _aiService.generateMissionWithAi(
        currentMessage.isEmpty ? "Generiere eine kurze, prägnante Nachricht für den Spieler bei einem Geofence-Trigger." : "Generiere eine kurze, prägnante Nachricht für den Spieler bei einem Geofence-Trigger basierend auf: $currentMessage",
        systemPrompt: systemPrompt,
        aiLanguage: widget.hunt.aiLanguage,
      );

      if (generatedRawMessage != null && generatedRawMessage.isNotEmpty && mounted) {
        String finalMessage = generatedRawMessage;
        try {
          final jsonResponse = jsonDecode(generatedRawMessage);
          if (jsonResponse is Map && jsonResponse.containsKey('message')) {
            finalMessage = jsonResponse['message'] as String;
          } else if (jsonResponse is Map && jsonResponse.containsKey('description')) {
            finalMessage = jsonResponse['description'] as String;
          } else if (jsonResponse is Map && jsonResponse.containsKey('content')) {
            finalMessage = jsonResponse['content'] as String;
          }
        } catch (e) {
          debugPrint('Warning: Could not parse AI generated message as JSON. Using raw text. Error: $e');
        }
        setState(() {
          _messageController.text = finalMessage;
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

  /// Startet oder stoppt die Audioaufnahme.
  Future<void> _toggleRecording() async {
    if (!_isRecorderInitialized) return;

    if (_audioRecorder.isRecording) {
      final pathValue = await _audioRecorder.stopRecorder();
      if (pathValue != null) {
        final dir = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_geofence_audio.m4a';
        final newPath = path.join(dir.path, fileName);
        await File(pathValue).copy(newPath);
        setState(() {
          _mediaContentPathController.text = 'file://$newPath';
        });
      }
      if (mounted) setState(() => _isRecording = false);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = path.join(dir.path, '${_uuid.v4()}.m4a');
      await _audioRecorder.startRecorder(toFile: filePath, codec: Codec.aacMP4);
      if (mounted) setState(() => _isRecording = true);
    }
  }

  /// Öffnet den Karten-Auswahl-Bildschirm.
  Future<void> _openMapPicker() async {
    final initialLat = double.tryParse(_latitudeController.text);
    final initialLon = double.tryParse(_longitudeController.text);
    final initialRad = double.tryParse(_radiusController.text);

    final result = await Navigator.push<MapPickerResult>(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          initialPoint: (initialLat != null && initialLon != null)
              ? LatLng(initialLat, initialLon)
              : null,
          initialRadius: initialRad ?? 50.0,
        ),
      ),
    );

    debugPrint('MapPicker result: ${result?.point.latitude}, ${result?.point.longitude}');

    if (result != null && mounted) {
      setState(() {
        _latitudeController.text = result.point.latitude.toStringAsFixed(6);
        _longitudeController.text = result.point.longitude.toStringAsFixed(6);
        if (result.radius != null) {
          _radiusController.text = result.radius!.toInt().toString();
        }
      });
    }
  }

  /// Ruft den aktuellen Standort des Geräts ab und füllt die Formularfelder aus.
  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      var permission = await Permission.location.request();
      if (permission.isGranted) {
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);
        setState(() {
          _latitudeController.text = position.latitude.toString();
          _longitudeController.text = position.longitude.toString();
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Standort-Berechtigung wurde verweigert.'),
            backgroundColor: Colors.red,
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Standort konnte nicht abgerufen werden: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
      }
    }
  }

  /// Speichert den Geofence-Trigger.
  ///
  /// Validiert das Formular und ruft die `onSave`-Callback-Funktion mit dem
  /// neuen oder aktualisierten [GeofenceTrigger]-Objekt auf.
  void _save() {
    if (_formKey.currentState!.validate()) {
      final trigger = GeofenceTrigger(
        id: _idController.text.trim(),
        message: _messageController.text.trim(),
        latitude: double.parse(_latitudeController.text.trim()),
        longitude: double.parse(_longitudeController.text.trim()),
        radius: double.parse(_radiusController.text.trim()),
        rewardItemId: _selectedRewardItemId,
        hasBeenTriggered: widget.existingTrigger?.hasBeenTriggered ?? false,
        mediaType: _selectedMediaType == GeofenceMediaType.none ? null : _selectedMediaType.toString().split('.').last,
        mediaContentPath: _mediaContentPathController.text.trim().isEmpty ? null : _mediaContentPathController.text.trim(),
        autoPlayMedia: _autoPlayMedia,
        notebookEntry: _notebookEntryController.text.trim().isEmpty ? null : _notebookEntryController.text.trim(),
      );
      widget.onSave(trigger);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Trigger bearbeiten' : 'Neuer Trigger'),
        actions: [IconButton(onPressed: _save, icon: const Icon(Icons.save))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _idController,
              decoration: const InputDecoration(
                labelText: 'Eindeutige ID',
                hintText: 'z.B. PARK_EINGANG (keine Leerzeichen)',
              ),
              validator: (value) {
                final id = value?.trim() ?? '';
                if (id.isEmpty) {
                  return 'Die ID darf nicht leer sein.';
                }
                if (id.contains(' ')) {
                  return 'Die ID darf keine Leerzeichen enthalten.';
                }
                final otherIds = List<String>.from(widget.existingTriggerIds);
                if (_isEditing) {
                  otherIds.remove(widget.existingTrigger!.id);
                }
                if (otherIds.contains(id)) {
                  return 'Diese ID wird bereits verwendet.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Nachricht für den Spieler',
                hintText: 'z.B. Du hast eine versteckte Notiz gefunden!',
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Nachricht ist ein Pflichtfeld.' : null,
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.auto_awesome),
              label: const Text('KI-Nachricht generieren'),
              onPressed: _handleGenerateAiMessage,
            ),
            const SizedBox(height: 24),
            Text('Standort & Radius',
                style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.map_outlined),
                label: const Text('Ort auf Karte auswählen'),
                onPressed: _openMapPicker,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _latitudeController,
              decoration: const InputDecoration(labelText: 'Breitengrad (Latitude)'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) =>
                  (v == null || v.isEmpty || double.tryParse(v) == null)
                      ? 'Breitengrad erforderlich'
                      : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _longitudeController,
              decoration: const InputDecoration(labelText: 'Längengrad (Longitude)'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) =>
                  (v == null || v.isEmpty || double.tryParse(v) == null)
                      ? 'Längengrad erforderlich'
                      : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _radiusController,
              decoration: const InputDecoration(
                  labelText: 'Radius in Metern', hintText: 'z.B. 20'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) =>
                  (v == null || v.isEmpty || int.tryParse(v) == null)
                      ? 'Radius erforderlich'
                      : null,
            ),
            const SizedBox(height: 16),
            Center(
              child: _isFetchingLocation
                  ? const CircularProgressIndicator()
                  : OutlinedButton.icon(
                      icon: const Icon(Icons.my_location),
                      label: const Text('Aktuellen Standort eintragen'),
                      onPressed: _getCurrentLocation,
                    ),
            ),
            const SizedBox(height: 24),
            Text('Optionale Belohnung',
                style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 16),
            _buildItemDropdown(),
            const SizedBox(height: 24),
            Text('Medien-Inhalt (optional)',
                style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 16),
            DropdownButtonFormField<GeofenceMediaType>(
              value: _selectedMediaType,
              items: const [
                DropdownMenuItem(value: GeofenceMediaType.none, child: Text('Kein Medien-Inhalt')),
                DropdownMenuItem(value: GeofenceMediaType.image, child: Text('Bild')),
                DropdownMenuItem(value: GeofenceMediaType.video, child: Text('Video')),
                DropdownMenuItem(value: GeofenceMediaType.audio, child: Text('Audio')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedMediaType = value ?? GeofenceMediaType.none;
                  _mediaContentPathController.clear();
                });
              },
              decoration: const InputDecoration(labelText: 'Medien-Typ'),
            ),
            if (_selectedMediaType != GeofenceMediaType.none) ...[
              const SizedBox(height: 16),
              _buildMediaContentField(),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Medien automatisch abspielen'),
                value: _autoPlayMedia,
                onChanged: (value) {
                  setState(() {
                    _autoPlayMedia = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
            ],
            const SizedBox(height: 24),
            Text('Notizbuch (optional)',
                style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notebookEntryController,
              decoration: const InputDecoration(
                labelText: 'Eintrag für das Logbuch',
                hintText: 'Dieser Text wird beim Auslösen dem Logbuch hinzugefügt.',
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }

  /// Baut das Feld zur Auswahl des Medieninhalts basierend auf dem [_selectedMediaType].
  Widget _buildMediaContentField() {
    switch (_selectedMediaType) {
      case GeofenceMediaType.image:
      case GeofenceMediaType.video:
        return Column(
          children: [
            if (_mediaContentPathController.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: SizedBox(
                  height: 150,
                  child: _mediaContentPathController.text.startsWith('file://')
                      ? Image.file(File(_mediaContentPathController.text.replaceFirst('file://', '')), fit: BoxFit.contain)
                      : Image.asset(_mediaContentPathController.text, fit: BoxFit.contain),
                ),
              ),
            TextFormField(
              controller: _mediaContentPathController,
              readOnly: true,
              decoration: InputDecoration(labelText: 'Dateipfad (${_selectedMediaType.name})'),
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
                    onPressed: () => _handlePickMedia(ImageSource.gallery, _selectedMediaType.name)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: const Text('Kamera', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8)),
                    onPressed: () => _handlePickMedia(ImageSource.camera, _selectedMediaType.name)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('KI-Bild', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8)),
                    onPressed: _handleGenerateAiImage)),
            ]),
          ],
        );
      case GeofenceMediaType.audio:
        return Column(
          children: [
            TextFormField(
              controller: _mediaContentPathController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Dateipfad (audio)'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: Icon(_isRecording ? Icons.stop : Icons.mic),
              label: Text(_isRecording ? 'Stopp' : 'Aufnehmen'),
              onPressed: _toggleRecording,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _isRecording ? Colors.red : null),
            ),
          ],
        );
      case GeofenceMediaType.none:
      default:
        return const SizedBox.shrink();
    }
  }

  /// Baut ein Dropdown-Menü zur Auswahl eines Belohnungs-Items.
  Widget _buildItemDropdown() {
    final items = widget.hunt.items.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    final dropdownItems = [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Kein Item', style: TextStyle(fontStyle: FontStyle.italic)),
      ),
      ...items.map((item) {
        return DropdownMenuItem<String>(
          value: item.id,
          child: Text(item.name),
        );
      }),
    ];

    return DropdownButtonFormField<String>(
      initialValue: _selectedRewardItemId,
      items: dropdownItems,
      onChanged: (itemId) {
        setState(() {
          _selectedRewardItemId = itemId;
        });
      },
      decoration: const InputDecoration(
        labelText: 'Belohnungs-Item',
        hintText: 'Spieler erhält dieses Item, wenn der Trigger auslöst',
      ),
    );
  }
}