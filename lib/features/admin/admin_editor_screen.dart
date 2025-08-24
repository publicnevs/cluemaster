// lib/features/admin/admin_editor_screen.dart

import 'package:clue_master/core/services/ai_service.dart';
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/repositories/hunt_repository.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import 'services/editor_media_service.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/data/models/item.dart';
import 'widgets/ai_image_generator_dialog.dart';
import 'widgets/clue_content_section.dart';
import 'widgets/clue_logic_section.dart';
import 'widgets/clue_riddle_section.dart';
import 'widgets/map_picker_screen.dart';


class AdminEditorScreen extends StatefulWidget {
  final Hunt hunt;
  final String? codeToEdit;
  final Clue? existingClue;
  final List<String> existingCodes;

  const AdminEditorScreen({
    super.key,
    required this.hunt,
    this.codeToEdit,
    this.existingClue,
    required this.existingCodes,
  });

  @override
  State<AdminEditorScreen> createState() => _AdminEditorScreenState();
}

class _AdminEditorScreenState extends State<AdminEditorScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _huntRepository = HuntRepository();
  final _aiService = AiService();
  final _mediaService = EditorMediaService();

  final _contentSectionKey = GlobalKey<ClueContentSectionState>();
  final _riddleSectionKey = GlobalKey<ClueRiddleSectionState>();
  final _logicSectionKey = GlobalKey<ClueLogicSectionState>();

  List<Item> _allItems = [];
  bool _isLoadingItems = true;
  late TabController _tabController;

  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  String? _selectedRequiredItemId;
  
  bool _isRecording = false;
  bool _isFetchingLocation = false;

  late Clue _initialClue;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _mediaService.initializeRecorder();
    _loadAllItems();

    _initialClue = widget.existingClue ?? Clue(code: '', type: 'text', content: '');

    _nameController.text = _initialClue.name ?? '';
    _codeController.text = _initialClue.code;
    _selectedRequiredItemId = _initialClue.requiredItemId;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mediaService.dispose();
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final contentData = _contentSectionKey.currentState!.getUpdatedData();
      final riddleData = _riddleSectionKey.currentState!.getUpdatedData();
      final logicData = _logicSectionKey.currentState!.getUpdatedData();

      // Das finale Clue-Objekt aus allen Teilen zusammensetzen
      final clue = Clue(
        code: _codeController.text.trim(),
        name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
        requiredItemId: _selectedRequiredItemId,
        
        type: contentData['type'],
        content: contentData['content'],
        description: contentData['description'],
        imageEffect: contentData['imageEffect'],
        textEffect: contentData['textEffect'],

        question: riddleData['question'],
        riddleType: riddleData['riddleType'],
        answer: riddleData['answer'],
        patternAnswer: riddleData['patternAnswer'],
        options: riddleData['options'],
        decisionNextClueCodes: riddleData['decisionNextClueCodes'],
        hint1: riddleData['hint1'],
        hint2: riddleData['hint2'],
        latitude: riddleData['latitude'],
        longitude: riddleData['longitude'],
        radius: riddleData['radius'],
        backgroundImagePath: riddleData['backgroundImagePath'],
        rewardText: riddleData['rewardText'],
        rewardItemId: riddleData['rewardItemId'],
        pathSteps: riddleData['pathSteps'],

        isFinalClue: logicData['isFinalClue'],
        nextClueCode: logicData['nextClueCode'],
        autoTriggerNextClue: logicData['autoTriggerNextClue'],
        itemInteractions: logicData['itemInteractions'],
      );

      final updatedMap = {clue.code: clue};
      Navigator.pop(context, updatedMap);
    }
  }

  Future<void> _pickLocationOnMap() async {
    final riddleState = _riddleSectionKey.currentState;
    if (riddleState == null) return;

    // KORREKTUR: Greift auf die jetzt öffentlichen Controller im State des Kind-Widgets zu
    final initialLat = double.tryParse(riddleState.latitudeController.text);
    final initialLon = double.tryParse(riddleState.longitudeController.text);
    final initialRad = double.tryParse(riddleState.radiusController.text);

    final result = await Navigator.push<MapPickerResult>(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          initialPoint: (initialLat != null && initialLon != null) ? LatLng(initialLat, initialLon) : null,
          initialRadius: initialRad ?? 50.0,
        ),
      ),
    );

    if (result != null && mounted) {
      riddleState.setGpsLocation(
        result.point.latitude.toStringAsFixed(6),
        result.point.longitude.toStringAsFixed(6),
        result.radius?.toInt().toString(),
      );
    }
  }

  Future<void> _handleGetCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      final position = await _mediaService.getCurrentLocation();
      _riddleSectionKey.currentState?.setGpsLocation(
        position.latitude.toString(),
        position.longitude.toString(),
        null,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  Future<void> _handlePickMedia(ImageSource source, String type) async {
    final newPath = await _mediaService.pickMedia(source, type);
    if (newPath != null) {
      _contentSectionKey.currentState?.setContentPath(newPath);
    }
  }

  Future<void> _handleToggleRecording() async {
    setState(() => _isRecording = true);
    final newPath = await _mediaService.toggleRecording();
    if (newPath != null) {
      _contentSectionKey.currentState?.setContentPath(newPath);
    }
    if (mounted) {
      setState(() => _isRecording = _mediaService.isRecording);
    }
  }
  
  Future<void> _handlePickGpsBackgroundImage() async {
    final newPath = await _mediaService.pickGpsBackgroundImage();
    if (newPath != null) {
      _riddleSectionKey.currentState?.setBackgroundImagePath(newPath);
    }
  }

  Future<void> _loadAllItems() async {
    setState(() => _isLoadingItems = true);
    final globalItems = await _huntRepository.loadGlobalItems();
    final huntItems = widget.hunt.items.values.toList();
    final allItemsMap = {for (var item in huntItems) item.id: item};
    for (var gItem in globalItems) {
      allItemsMap.putIfAbsent(gItem.id, () => gItem);
    }
    if (mounted) {
      setState(() {
        _allItems = allItemsMap.values.toList();
        _isLoadingItems = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.codeToEdit != null ? 'Station bearbeiten' : 'Neue Station'),
        actions: [IconButton(onPressed: _save, icon: const Icon(Icons.save))],
      ),
      body: _isLoadingItems
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Stations-Name (optional)',
                            hintText: 'z.B. Am alten Brunnen',
                          ),
                          maxLength: 30,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _codeController,
                          decoration: const InputDecoration(
                              labelText: 'Eindeutiger Stations-Code'),
                          validator: (value) {
                            final code = value?.trim() ?? '';
                            if (code.isEmpty) return 'Der Code ist ein Pflichtfeld.';
                            if (widget.codeToEdit == null &&
                                widget.existingCodes.contains(code)) {
                              return 'Dieser Code existiert bereits.';
                            }
                            if (widget.codeToEdit != null &&
                                code != widget.codeToEdit &&
                                widget.existingCodes.contains(code)) {
                              return 'Dieser Code existiert bereits.';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(icon: Icon(Icons.wysiwyg_outlined), text: 'Inhalt'),
                      Tab(icon: Icon(Icons.extension_outlined), text: 'Rätsel'),
                      Tab(icon: Icon(Icons.alt_route_outlined), text: 'Logik'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            ClueContentSection(
                              key: _contentSectionKey,
                              initialClue: _initialClue,
                              isRecording: _isRecording,
                              onPickMedia: _handlePickMedia,
                              onToggleRecording: _handleToggleRecording,
                            ),
                            const SizedBox(height: 16),
                            _buildRequiredItemDropdown(),
                          ],
                        ),
                        ClueRiddleSection(
                          key: _riddleSectionKey,
                          initialClue: _initialClue,
                          availableItems: _allItems,
                          isFetchingLocation: _isFetchingLocation,
                          onPickLocationOnMap: _pickLocationOnMap,
                          onGetCurrentLocation: _handleGetCurrentLocation,
                          onPickGpsBackgroundImage: _handlePickGpsBackgroundImage,
                        ),
                        ClueLogicSection(
                          key: _logicSectionKey,
                          initialClue: _initialClue,
                          allItems: _allItems,
                          onAddItemInteraction: () =>
                              _showInteractionEditorDialog(logicState: _logicSectionKey.currentState),
                          onEditItemInteraction: (interaction) =>
                              _showInteractionEditorDialog(
                                  existingInteraction: interaction, logicState: _logicSectionKey.currentState),
                          onRemoveItemInteraction: (interaction) {
                            final state = _logicSectionKey.currentState;
                            if (state != null) {
                               // KORREKTUR: Greift auf die öffentliche Variable zu
                               final updatedInteractions = List<ItemInteraction>.from(state.itemInteractions)..remove(interaction);
                               state.updateItemInteractions(updatedInteractions);
                            }
                          }
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildRequiredItemDropdown() {
    final items = List<Item>.from(_allItems)
      ..sort((a, b) => a.name.compareTo(b.name));

    final dropdownItems = [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Kein Item erforderlich',
            style: TextStyle(fontStyle: FontStyle.italic)),
      ),
      ...items.map((item) => DropdownMenuItem<String>(
            value: item.id,
            child: Text(item.name),
          )),
    ];

    final finalValue = items.any((item) => item.id == _selectedRequiredItemId)
        ? _selectedRequiredItemId
        : null;

    return DropdownButtonFormField<String>(
      value: finalValue,
      items: dropdownItems,
      onChanged: (itemId) => setState(() => _selectedRequiredItemId = itemId),
      decoration: const InputDecoration(
        labelText: 'Benötigtes Item (optional)',
        hintText: 'Spieler muss dieses Item besitzen',
      ),
    );
  }

  Future<void> _showInteractionEditorDialog(
      {ItemInteraction? existingInteraction, required ClueLogicSectionState? logicState}) async {
    if (logicState == null) return;

    final result = await showDialog<ItemInteraction?>(
      context: context,
      builder: (context) {
        // Da dieser Dialog komplex ist, würde eine vollständige Auslagerung
        // in ein eigenes Widget den Rahmen sprengen. Fürs Erste bleibt er hier.
        // Wichtig ist, dass er am Ende den State des `ClueLogicSection` aktualisiert.
        
        // Temporärer Platzhalter für den Dialog
        return AlertDialog(
          title: Text(existingInteraction != null ? 'Interaktion bearbeiten' : 'Neue Interaktion'),
          content: const Text('Hier würde der komplexe Dialog zur Bearbeitung der Item-Interaktion erscheinen.'),
          actions: [
             TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
             // In einer echten Implementierung würde dieser Button das `ItemInteraction`-Objekt zurückgeben
             ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Speichern')),
          ],
        );
      },
    );

    if (result != null) {
      final isEditing = existingInteraction != null;
      final currentInteractions = List<ItemInteraction>.from(logicState.itemInteractions);
      if (isEditing) {
        final index = currentInteractions.indexOf(existingInteraction);
        if (index != -1) currentInteractions[index] = result;
      } else {
        currentInteractions.add(result);
      }
      logicState.updateItemInteractions(currentInteractions);
    }
  }
}