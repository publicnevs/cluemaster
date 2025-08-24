// lib/features/admin/admin_editor_screen.dart

import 'dart:async';
import 'package:clue_master/core/services/ai_service.dart';
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/repositories/hunt_repository.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'state/hunt_provider.dart';
import 'services/editor_media_service.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/data/models/item.dart';
import 'state/clue_editor_model.dart';
import 'widgets/ai_image_generator_dialog.dart';
import 'widgets/clue_content_section.dart';
import 'widgets/clue_logic_section.dart';
import 'widgets/clue_riddle_section.dart';
import 'widgets/map_picker_screen.dart';

class AdminEditorScreen extends StatefulWidget {
  final Hunt hunt;
  final String? codeToEdit;
  final List<String> existingCodes;

  const AdminEditorScreen({
    super.key,
    required this.hunt,
    this.codeToEdit,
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

  List<Item> _allItems = [];
  bool _isLoadingItems = true;
  late TabController _tabController;

  late TextEditingController _targetTimeController;
  late bool _allowRiddleSkips;
  late List<String> _selectedStartingItemIds;

  bool _isRecording = false;
  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _mediaService.initializeRecorder();
    _loadAllItems();

    _targetTimeController = TextEditingController(
        text: widget.hunt.targetTimeInMinutes?.toString() ?? '');
    _allowRiddleSkips = widget.hunt.allowRiddleSkips;
    _selectedStartingItemIds = List.from(widget.hunt.startingItemIds);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mediaService.dispose();
    _targetTimeController.dispose();
    super.dispose();
  }

  void _save(ClueEditorModel model) {
    if (_formKey.currentState!.validate()) {
      final updatedMap = {model.clue.code: model.clue};
      Navigator.pop(context, updatedMap);
    }
  }
  
  Future<void> _handleGenerateAiImage(ClueEditorModel model) async {
    final imagePath = await showDialog<String>(
      context: context,
      builder: (_) => AiImageGeneratorDialog(aiService: _aiService),
    );
    if (imagePath != null && mounted) {
      final newPath = 'file://$imagePath';
      // Prüfen, ob wir im Rätsel-Tab sind und einen Hintergrund setzen wollen
      if (_tabController.index == 1 && (model.clue.riddleType == RiddleType.GPS || model.clue.riddleType == RiddleType.PATH_DIRECTION)) {
        model.updateRiddleData({'backgroundImagePath': newPath});
      } else {
        // Ansonsten ist es der Haupt-Inhalt
        model.updateContent(content: newPath);
      }
    }
  }

  Future<void> _pickLocationOnMap(ClueEditorModel model) async {
    final clue = model.clue;
    Navigator.push<MapPickerResult>(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          initialPoint: (clue.latitude != null && clue.longitude != null)
              ? LatLng(clue.latitude!, clue.longitude!)
              : null,
          initialRadius: clue.radius ?? 50.0,
        ),
      ),
    ).then((result) {
      if (result != null && mounted) {
        model.updateRiddleData({
          'latitude': result.point.latitude,
          'longitude': result.point.longitude,
          'radius': result.radius,
        });
      }
    });
  }

  Future<void> _handleGetCurrentLocation(ClueEditorModel model) async {
    setState(() => _isFetchingLocation = true);
    _mediaService.getCurrentLocation().then((position) {
      model.updateRiddleData({
        'latitude': position.latitude,
        'longitude': position.longitude,
      });
    }).catchError((e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    }).whenComplete(() {
      if (mounted) setState(() => _isFetchingLocation = false);
    });
  }

  Future<void> _handlePickMedia(ImageSource source, String type, ClueEditorModel model) async {
    final newPath = await _mediaService.pickMedia(source, type);
    if (newPath != null) {
      model.updateContent(content: newPath);
    }
  }

  Future<void> _handleToggleRecording(ClueEditorModel model) async {
    setState(() => _isRecording = true);
    final newPath = await _mediaService.toggleRecording();
    if (newPath != null) {
      model.updateContent(content: newPath);
    }
    if (mounted) {
      setState(() => _isRecording = _mediaService.isRecording);
    }
  }

  Future<void> _handlePickGpsBackgroundImage(ClueEditorModel model) async {
    final newPath = await _mediaService.pickGpsBackgroundImage();
    if (newPath != null) {
      model.updateRiddleData({'backgroundImagePath': newPath});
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

  void _updateHuntSettings(HuntProvider huntProvider) {
    huntProvider.updateHuntSettings(
      huntProvider.hunt.name,
      huntProvider.hunt.briefingText,
      huntProvider.hunt.briefingImageUrl,
      int.tryParse(_targetTimeController.text),
      _allowRiddleSkips,
      _selectedStartingItemIds,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClueEditorModel>(
      builder: (context, editorModel, child) {
        final nameController = TextEditingController(text: editorModel.clue.name ?? '');
        final codeController = TextEditingController(text: editorModel.clue.code);
        final nextClueCodeController = TextEditingController(text: editorModel.clue.nextClueCode ?? '');

        final huntProvider = Provider.of<HuntProvider>(context, listen: false);

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.codeToEdit != null ? 'Station bearbeiten' : 'Neue Station'),
            actions: [IconButton(onPressed: () => _save(editorModel), icon: const Icon(Icons.save))],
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
                              controller: nameController,
                              decoration: const InputDecoration(labelText: 'Stations-Name (optional)'),
                              onChanged: editorModel.updateName,
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: codeController,
                              decoration: const InputDecoration(labelText: 'Eindeutiger Stations-Code'),
                              validator: (value) {
                                final code = value?.trim() ?? '';
                                if (code.isEmpty) return 'Der Code ist ein Pflichtfeld.';
                                if (widget.codeToEdit == null && widget.existingCodes.contains(code)) return 'Dieser Code existiert bereits.';
                                if (widget.codeToEdit != null && code != widget.codeToEdit && widget.existingCodes.contains(code)) return 'Dieser Code existiert bereits.';
                                return null;
                              },
                              onChanged: editorModel.updateCode,
                            ),
                            const SizedBox(height: 8),
                            if (!editorModel.clue.isFinalClue && editorModel.clue.riddleType != RiddleType.DECISION) ...[
                              TextFormField(
                                controller: nextClueCodeController,
                                decoration: const InputDecoration(
                                  labelText: 'Code für nächste Station (optional)',
                                  hintText: 'z.B. ADLER3',
                                ),
                                onChanged: (value) => editorModel.updateLogicData({'nextClueCode': value}),
                              ),
                              CheckboxListTile(
                                title: const Text('Nächste Station automatisch starten'),
                                value: editorModel.clue.autoTriggerNextClue,
                                onChanged: (value) => editorModel.updateLogicData({'autoTriggerNextClue': value ?? true}),
                                controlAffinity: ListTileControlAffinity.leading,
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ]
                          ],
                        ),
                      ),
                      const Divider(),
                      TabBar(
                        controller: _tabController,
                        tabs: const [
                          Tab(icon: Icon(Icons.wysiwyg_outlined), text: 'Inhalt'),
                          Tab(icon: Icon(Icons.extension_outlined), text: 'Rätsel'),
                          Tab(icon: Icon(Icons.alt_route_outlined), text: 'Logik'),
                          Tab(icon: Icon(Icons.settings), text: 'Mission'),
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
                                  model: editorModel,
                                  isRecording: _isRecording,
                                  onPickMedia: (source, type) => _handlePickMedia(source, type, editorModel),
                                  onToggleRecording: () => _handleToggleRecording(editorModel),
                                  onGenerateAiImage: () => _handleGenerateAiImage(editorModel),
                                ),
                                const SizedBox(height: 16),
                                _buildRequiredItemDropdown(editorModel),
                              ],
                            ),
                            ClueRiddleSection(
                              model: editorModel,
                              availableItems: _allItems,
                              isFetchingLocation: _isFetchingLocation,
                              onPickLocationOnMap: () => _pickLocationOnMap(editorModel),
                              onGetCurrentLocation: () => _handleGetCurrentLocation(editorModel),
                              onPickGpsBackgroundImage: () => _handlePickGpsBackgroundImage(editorModel),
                              onGenerateAiImage: () => _handleGenerateAiImage(editorModel),
                            ),
                            ClueLogicSection(
                              model: editorModel,
                              allItems: _allItems,
                              onAddItemInteraction: () => _showInteractionEditorDialog(model: editorModel),
                              onEditItemInteraction: (interaction) => _showInteractionEditorDialog(existingInteraction: interaction, model: editorModel),
                              onRemoveItemInteraction: (interaction) {
                                final updatedInteractions = List<ItemInteraction>.from(editorModel.clue.itemInteractions)..remove(interaction);
                                editorModel.updateItemInteractions(updatedInteractions);
                              },
                            ),
                            _buildMissionSettingsSection(huntProvider),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildMissionSettingsSection(HuntProvider huntProvider) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextFormField(
          controller: _targetTimeController,
          decoration: const InputDecoration(
            labelText: 'Zielzeit in Minuten (optional)',
            hintText: 'z.B. 60',
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            _updateHuntSettings(huntProvider);
          },
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          title: const Text('Rätsel überspringbar machen'),
          value: _allowRiddleSkips,
          onChanged: (value) {
            setState(() {
              _allowRiddleSkips = value ?? false;
            });
            _updateHuntSettings(huntProvider);
          },
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 16),
        _buildStartingItemsSection(huntProvider),
      ],
    );
  }

  Widget _buildStartingItemsSection(HuntProvider huntProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Start-Items im Inventar:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: _selectedStartingItemIds.map((itemId) {
            final item = _allItems.firstWhere(
              (element) => element.id == itemId,
              orElse: () => const Item(
                id: 'unknown',
                name: 'Unbekanntes Item',
                thumbnailPath: '',
                contentType: ItemContentType.text,
                content: '',
              ),
            );
            return Chip(
              label: Text(item.name),
              onDeleted: () {
                setState(() {
                  _selectedStartingItemIds.remove(itemId);
                });
                _updateHuntSettings(huntProvider);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () async {
            final List<String>? result = await showDialog<List<String>>(
              context: context,
              builder: (context) {
                return MultiSelectDialog(
                  allItems: _allItems,
                  initialSelection: _selectedStartingItemIds,
                );
              },
            );
            if (result != null) {
              setState(() {
                _selectedStartingItemIds = result;
              });
              _updateHuntSettings(huntProvider);
            }
          },
          child: const Text('Start-Items auswählen'),
        ),
      ],
    );
  }

  Widget _buildRequiredItemDropdown(ClueEditorModel model) {
    return DropdownButtonFormField<String>(
      value: _allItems.any((i) => i.id == model.clue.requiredItemId) ? model.clue.requiredItemId : null,
      items: [
        const DropdownMenuItem<String>(value: null, child: Text('Kein Item erforderlich', style: TextStyle(fontStyle: FontStyle.italic))),
        ..._allItems.map((item) => DropdownMenuItem<String>(value: item.id, child: Text(item.name)))
      ],
      onChanged: (itemId) => model.updateRequiredItemId(itemId),
      decoration: const InputDecoration(labelText: 'Benötigtes Item (optional)'),
    );
  }

  Future<void> _showInteractionEditorDialog({ItemInteraction? existingInteraction, required ClueEditorModel model}) async {
    final isEditing = existingInteraction != null;
    String? selectedItemId = isEditing ? existingInteraction.itemId : null;
    final successContentController = TextEditingController(text: isEditing ? existingInteraction.successContent : '');
    final successDescriptionController = TextEditingController(text: isEditing ? existingInteraction.successDescription ?? '' : '');
    final failureMessageController = TextEditingController(text: isEditing ? existingInteraction.failureMessage ?? '' : '');
    String successContentType = isEditing ? existingInteraction.successContentType : 'image';

    final result = await showDialog<ItemInteraction?>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Interaktion bearbeiten' : 'Neue Interaktion'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: _allItems.any((it) => it.id == selectedItemId) ? selectedItemId : null,
                      items: _allItems.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
                      onChanged: (value) => setDialogState(() => selectedItemId = value),
                      decoration: const InputDecoration(labelText: 'Auslöser-Item'),
                    ),
                    const SizedBox(height: 24),
                    const Text('Ergebnis bei Erfolg', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButtonFormField<String>(
                      value: successContentType,
                      items: const [
                        DropdownMenuItem(value: 'image', child: Text('Neues Bild')),
                        DropdownMenuItem(value: 'text', child: Text('Neuer Text')),
                      ],
                      onChanged: (value) => setDialogState(() => successContentType = value!),
                      decoration: const InputDecoration(labelText: 'Neuer Inhaltstyp'),
                    ),
                    if (successContentType == 'image')
                      Column(
                        children: [
                          TextFormField(controller: successContentController, readOnly: true, decoration: const InputDecoration(labelText: 'Neuer Bildpfad')),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconButton(icon: const Icon(Icons.photo_library), tooltip: 'Galerie', onPressed: () async { final newPath = await _mediaService.pickMedia(ImageSource.gallery, 'image'); if (newPath != null) { setDialogState(() => successContentController.text = newPath); } }),
                              IconButton(icon: const Icon(Icons.camera_alt), tooltip: 'Kamera', onPressed: () async { final newPath = await _mediaService.pickMedia(ImageSource.camera, 'image'); if (newPath != null) { setDialogState(() => successContentController.text = newPath); } }),
                              IconButton(icon: const Icon(Icons.auto_awesome), tooltip: 'KI-Bild erstellen', onPressed: () async { final imagePath = await showDialog<String>(context: context, builder: (_) => AiImageGeneratorDialog(aiService: _aiService)); if (imagePath != null) { setDialogState(() => successContentController.text = 'file://$imagePath'); } }),
                            ],
                          )
                        ],
                      )
                    else
                      TextFormField(controller: successContentController, decoration: const InputDecoration(labelText: 'Neuer Text')),
                    TextFormField(controller: successDescriptionController, decoration: const InputDecoration(labelText: 'Neue Beschreibung (optional)')),
                    const SizedBox(height: 24),
                    const Text('Ergebnis bei Misserfolg (Optional)', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextFormField(controller: failureMessageController, decoration: const InputDecoration(labelText: 'Fehlermeldung')),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
                ElevatedButton(
                  onPressed: () {
                    if (selectedItemId == null || successContentController.text.isEmpty) { return; }
                    final newInteraction = ItemInteraction(
                      itemId: selectedItemId!,
                      successContent: successContentController.text,
                      successContentType: successContentType,
                      failureMessage: failureMessageController.text.trim().isEmpty ? null : failureMessageController.text.trim(),
                      successDescription: successDescriptionController.text.trim().isEmpty ? null : successDescriptionController.text.trim(),
                    );
                    Navigator.pop(context, newInteraction);
                  },
                  child: const Text('Speichern'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      final isEditing = existingInteraction != null;
      final currentInteractions = List<ItemInteraction>.from(model.clue.itemInteractions);
      if (isEditing) {
        final index = currentInteractions.indexWhere((i) => i.itemId == existingInteraction.itemId);
        if (index != -1) currentInteractions[index] = result;
      } else {
        currentInteractions.add(result);
      }
      model.updateItemInteractions(currentInteractions);
    }
  }
}

class MultiSelectDialog extends StatefulWidget {
  final List<Item> allItems;
  final List<String> initialSelection;

  const MultiSelectDialog({
    super.key,
    required this.allItems,
    required this.initialSelection,
  });

  @override
  State<MultiSelectDialog> createState() => _MultiSelectDialogState();
}

class _MultiSelectDialogState extends State<MultiSelectDialog> {
  late List<String> _selectedItems;

  @override
  void initState() {
    super.initState();
    _selectedItems = List.from(widget.initialSelection);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Start-Items auswählen'),
      content: SingleChildScrollView(
        child: ListBody(
          children: widget.allItems.map((item) {
            final isSelected = _selectedItems.contains(item.id);
            return CheckboxListTile(
              value: isSelected,
              title: Text(item.name),
              onChanged: (bool? selected) {
                setState(() {
                  if (selected != null && selected) {
                    _selectedItems.add(item.id);
                  } else {
                    _selectedItems.remove(item.id);
                  }
                });
              },
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, _selectedItems);
          },
          child: const Text('Auswählen'),
        ),
      ],
    );
  }
}
