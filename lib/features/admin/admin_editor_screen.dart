// lib/features/admin/admin_editor_screen.dart

import 'dart:async';
import 'dart:convert'; // Added for JSON parsing
import 'package:clue_master/core/services/ai_service.dart';
import 'package:clue_master/core/services/ai_prompt_library.dart';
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
import 'clue_test_screen.dart';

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

  late TabController _tabController;
  late TextEditingController _nameController;
  Timer? _debounce;

  late TextEditingController _targetTimeController;
  late bool _allowRiddleSkips;

  bool _isRecording = false;
  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _mediaService.initializeRecorder();
    _nameController = TextEditingController(); // Initialize here
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final editorModel = Provider.of<ClueEditorModel>(context, listen: false);
    if (_nameController.text != (editorModel.clue.name ?? '')) {
      _nameController.text = editorModel.clue.name ?? '';
    }
    _nameController.addListener(() {
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 750), () {
        if (mounted && _nameController.text != editorModel.clue.name) {
          editorModel.updateName(_nameController.text);
        }
      });
    });

    _targetTimeController = TextEditingController(
        text: widget.hunt.targetTimeInMinutes?.toString() ?? '');
    _allowRiddleSkips = widget.hunt.allowRiddleSkips;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose(); // Disposed here
    _debounce?.cancel();
    _mediaService.dispose();
    _targetTimeController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AdminEditorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final editorModel = Provider.of<ClueEditorModel>(context, listen: false);
    if (editorModel.clue.name != _nameController.text) {
      _nameController.text = editorModel.clue.name ?? '';
    }
  }
  

  void _save(ClueEditorModel model) {
    if (_formKey.currentState!.validate()) {
      final updatedMap = {model.clue.code: model.clue};
      Navigator.pop(context, updatedMap);
    }
  }

  void _testClue(Clue clue) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClueTestScreen(
          hunt: widget.hunt,
          clue: clue,
        ),
      ),
    );
  }
  
  Future<void> _handleGenerateAiImage(ClueEditorModel model) async {
    final imagePath = await showDialog<String>(
      context: context,
      builder: (_) => AiImageGeneratorDialog(
        aiService: _aiService,
        systemPrompt: widget.hunt.aiSystemPrompt, // Pass the system prompt
      ),
    );
    if (imagePath != null && mounted) {
      final newPath = 'file://$imagePath';
      // Aktualisiert jetzt immer das Haupt-Inhaltsbild
      model.updateContent(content: newPath);
    }
  }

  Future<void> _handleGenerateAiText(ClueEditorModel model) async {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('KI generiert Text...'),
          ],
        ),
        duration: Duration(days: 1), // Show indefinitely
      ),
    );

    try {
      final currentContent = model.clue.content ?? '';
      final effectiveArchetype = widget.hunt.archetype ?? AiPromptLibrary.defaultArchetype;
      final effectiveAgeGroup = widget.hunt.ageGroup ?? AiPromptLibrary.defaultAgeGroup;
      final effectiveModifiers = widget.hunt.selectedModifiers ?? [];

      final systemPrompt = AiPromptLibrary.generateSystemPrompt(
        archetype: effectiveArchetype,
        ageGroup: effectiveAgeGroup,
        selectedModifiers: effectiveModifiers,
      );

      if (systemPrompt == null) {
        throw Exception('Fehler beim Generieren des System-Prompts.');
      }

      final generatedRawText = await _aiService.generateMissionWithAi(
        currentContent.isEmpty ? "Generiere einen kurzen, prägnanten beschreibenden Text für eine Station." : "Generiere einen kurzen, prägnanten beschreibenden Text für eine Station basierend auf: $currentContent",
        systemPrompt: systemPrompt,
        aiLanguage: widget.hunt.aiLanguage,
      );

      if (generatedRawText != null && generatedRawText.isNotEmpty && mounted) {
        String finalContent = generatedRawText;
        try {
          final jsonResponse = jsonDecode(generatedRawText);
          if (jsonResponse is Map && jsonResponse.containsKey('description')) {
            finalContent = jsonResponse['description'] as String;
          } else if (jsonResponse is Map && jsonResponse.containsKey('content')) {
            finalContent = jsonResponse['content'] as String;
          }
        } catch (e) {
          debugPrint('Warning: Could not parse AI generated text as JSON. Using raw text. Error: $e');
          // Fallback to raw text if JSON parsing fails
        }
        model.updateContent(content: finalContent);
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

  Future<void> _handleGenerateAiDescription(ClueEditorModel model) async {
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
        duration: Duration(days: 1), // Show indefinitely
      ),
    );

    try {
      final currentDescription = model.clue.description ?? '';
      final effectiveArchetype = widget.hunt.archetype ?? AiPromptLibrary.defaultArchetype;
      final effectiveAgeGroup = widget.hunt.ageGroup ?? AiPromptLibrary.defaultAgeGroup;
      final effectiveModifiers = widget.hunt.selectedModifiers ?? [];

      final systemPrompt = AiPromptLibrary.generateSystemPrompt(
        archetype: effectiveArchetype,
        ageGroup: effectiveAgeGroup,
        selectedModifiers: effectiveModifiers,
      );

      if (systemPrompt == null) {
        throw Exception('Fehler beim Generieren des System-Prompts.');
      }

      final generatedRawDescription = await _aiService.generateMissionWithAi(
        currentDescription.isEmpty ? "Generiere eine sehr kurze, ein bis zwei Sätze lange Beschreibung für eine Station." : "Generiere eine sehr kurze, ein bis zwei Sätze lange Beschreibung für eine Station basierend auf: $currentDescription",
        systemPrompt: systemPrompt,
        aiLanguage: widget.hunt.aiLanguage,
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
          debugPrint('Warning: Could not parse AI generated description as JSON. Using raw text. Error: $e');
          // Fallback to raw text if JSON parsing fails
        }
        model.updateContent(description: finalDescription);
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
        debugPrint('AdminEditorScreen: Map location updated to ${result.point.latitude}, ${result.point.longitude}');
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
      debugPrint('AdminEditorScreen: GPS location updated to ${position.latitude}, ${position.longitude}');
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

  // NEUE, SAUBERE METHODE NUR FÜR HINTERGRUNDBILDER
  Future<void> _handleGenerateAiBackground(ClueEditorModel model) async {
    final imagePath = await Navigator.push<String>( // Changed showDialog to Navigator.push
      context,
      MaterialPageRoute(
        builder: (_) => AiImageGeneratorDialog(
          aiService: _aiService,
          systemPrompt: widget.hunt.aiSystemPrompt, // Pass the system prompt
        ),
        fullscreenDialog: true, // Added fullscreenDialog
      ),
    );
    if (imagePath != null && mounted) {
      final newPath = 'file://$imagePath';
      // Aktualisiert direkt und ohne Umwege das Hintergrundbild
      model.updateRiddleData({'backgroundImagePath': newPath});
    }
  }

  void _updateHuntSettings(HuntProvider huntProvider) {
    huntProvider.updateHuntSettings(
      huntProvider.hunt.name,
      huntProvider.hunt.briefingText,
      huntProvider.hunt.briefingImageUrl,
      int.tryParse(_targetTimeController.text),
      _allowRiddleSkips,
      huntProvider.hunt.showDashboard,
      huntProvider.hunt.archetype, // Pass existing archetype
      huntProvider.hunt.ageGroup, // Pass existing ageGroup
      huntProvider.hunt.aiSystemPrompt, // Pass existing aiSystemPrompt
      huntProvider.hunt.selectedModifiers, // Pass existing selectedModifiers
      huntProvider.hunt.aiLanguage, // Pass existing aiLanguage
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClueEditorModel>(
      builder: (context, editorModel, child) {
        final huntProvider = Provider.of<HuntProvider>(context, listen: false);

        // Combine default global items and hunt-specific items
        final List<Item> allItems = [];
        allItems.addAll(HuntRepository.defaultGlobalItems);
        allItems.addAll(huntProvider.hunt.items.values);
        // Ensure uniqueness if there are overlaps (e.g., if a default item is also in hunt.items)
        final allItemsMap = {for (var item in allItems) item.id: item};
        final combinedAllItems = allItemsMap.values.toList();


        return Scaffold(
          appBar: AppBar(
            title: Text(widget.codeToEdit != null ? 'Stationseditor' : 'Neue Station'),
            actions: [
              IconButton(
                onPressed: () => _testClue(editorModel.clue),
                icon: const Icon(Icons.play_arrow),
                tooltip: 'Station testen',
              ),
              IconButton(onPressed: () => _save(editorModel), icon: const Icon(Icons.save)),
            ],
          ),
          body: Form(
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
                                labelText: 'Stations-Name',
                                isDense: true,
                              ),
                              onChanged: editorModel.updateName,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Autocomplete<String>(
                                    // KORREKTUR: Setzt den Startwert des Textfeldes korrekt.
                                    initialValue: TextEditingValue(text: editorModel.clue.code),
                                    optionsBuilder: (TextEditingValue textEditingValue) {
                                      if (textEditingValue.text == '') {
                                        return const Iterable<String>.empty();
                                      }
                                      return widget.existingCodes.where((String option) {
                                        return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                                      });
                                    },
                                    onSelected: (String selection) {
                                      editorModel.updateCode(selection);
                                    },
                                    fieldViewBuilder: (BuildContext context,
                                        TextEditingController textEditingController,
                                        FocusNode focusNode,
                                        VoidCallback onFieldSubmitted) {
                                      return TextFormField(
                                        controller: textEditingController,
                                        focusNode: focusNode,
                                        decoration: const InputDecoration(
                                          labelText: 'Code',
                                          isDense: true,
                                        ),
                                        validator: (value) {
                                          final code = value?.trim() ?? '';
                                          if (code.isEmpty) return 'Der Code ist ein Pflichtfeld.';
                                          if (widget.codeToEdit == null && widget.existingCodes.contains(code)) return 'Dieser Code existiert bereits.';
                                          if (widget.codeToEdit != null && code != widget.codeToEdit && widget.existingCodes.contains(code)) return 'Dieser Code existiert bereits.';
                                          return null;
                                        },
                                        onChanged: editorModel.updateCode,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: Autocomplete<String>(
                                    // KORREKTUR: Setzt den Startwert auch für dieses Feld.
                                    initialValue: TextEditingValue(text: editorModel.clue.nextClueCode ?? ''),
                                    optionsBuilder: (TextEditingValue textEditingValue) {
                                      if (textEditingValue.text == '') {
                                        return widget.existingCodes;
                                      }
                                      return widget.existingCodes.where((String option) {
                                        return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                                      });
                                    },
                                    onSelected: (String selection) {
                                      editorModel.updateLogicData({'nextClueCode': selection});
                                    },
                                    fieldViewBuilder: (BuildContext context,
                                        TextEditingController textEditingController,
                                        FocusNode focusNode,
                                        VoidCallback onFieldSubmitted) {
                                      return TextFormField(
                                        controller: textEditingController,
                                        focusNode: focusNode,
                                        decoration: const InputDecoration(
                                          labelText: 'Nächster Code',
                                          hintText: 'z.B. ADLER3',
                                          isDense: true,
                                        ),
                                        onChanged: (value) => editorModel.updateLogicData({'nextClueCode': value}),
                                      );
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: Column(
                                    children: [
                                      const Text('Auto', style: TextStyle(fontSize: 12, color: Colors.white70)),
                                      Checkbox(
                                        value: editorModel.clue.autoTriggerNextClue,
                                        onChanged: (value) => editorModel.updateLogicData({'autoTriggerNextClue': value ?? true}),
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      TabBar(
                        controller: _tabController,
                        tabs: const [
                          Tab(icon: Icon(Icons.wysiwyg_outlined, size: 20), text: 'Inhalt'),
                          Tab(icon: Icon(Icons.extension_outlined, size: 20), text: 'Rätsel'),
                          Tab(icon: Icon(Icons.alt_route_outlined, size: 20), text: 'Logik'),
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
                                  onGenerateAiText: () => _handleGenerateAiText(editorModel),
                                  onGenerateAiDescription: () => _handleGenerateAiDescription(editorModel),
                                ),
                                const SizedBox(height: 16),
                                _buildRequiredItemDropdown(editorModel, combinedAllItems), // Pass combinedAllItems
                              ],
                            ),
                            ClueRiddleSection(
                              model: editorModel,
                              availableItems: combinedAllItems, // Pass combinedAllItems
                              isFetchingLocation: _isFetchingLocation,
                              onPickLocationOnMap: () => _pickLocationOnMap(editorModel),
                              onGetCurrentLocation: () => _handleGetCurrentLocation(editorModel),
                              onPickGpsBackgroundImage: () => _handlePickGpsBackgroundImage(editorModel),
                              onGenerateAiImage: () => _handleGenerateAiBackground(editorModel),
                              allowRiddleSkips: _allowRiddleSkips, // Pass the hunt-level setting
                              onAllowRiddleSkipsChanged: (value) { // Pass the onChanged callback
                                setState(() {
                                  _allowRiddleSkips = value ?? false;
                                });
                                _updateHuntSettings(huntProvider); // Update the hunt object
                              },
                            ),
                            ClueLogicSection(
                              model: editorModel,
                              allItems: combinedAllItems,
                              onAddItemInteraction: () async {
                                final newItem = await _showInteractionEditorDialog(model: editorModel, allItems: combinedAllItems);
                                if (newItem != null) {
                                  final updatedInteractions = List<ItemInteraction>.from(editorModel.clue.itemInteractions)..add(newItem);
                                  editorModel.updateItemInteractions(updatedInteractions);
                                }
                              },
                              onEditItemInteraction: (interaction) async {
                                final editedItem = await _showInteractionEditorDialog(existingInteraction: interaction, model: editorModel, allItems: combinedAllItems);
                                if (editedItem != null) {
                                  final updatedInteractions = List<ItemInteraction>.from(editorModel.clue.itemInteractions);
                                  final index = updatedInteractions.indexWhere((i) => i.itemId == interaction.itemId);
                                  if (index != -1) {
                                    updatedInteractions[index] = editedItem;
                                    editorModel.updateItemInteractions(updatedInteractions);
                                  }
                                }
                              },
                              onRemoveItemInteraction: (interaction) {
                                final updatedInteractions = List<ItemInteraction>.from(editorModel.clue.itemInteractions)..remove(interaction);
                                editorModel.updateItemInteractions(updatedInteractions);
                              },
                            ),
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
            ...allItems.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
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

  Widget _buildMissionSettingsSection(HuntProvider huntProvider) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextFormField(
          controller: _targetTimeController,
          decoration: const InputDecoration(
            labelText: 'Zielzeit in Minuten',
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
        ],
    );
  }

  // KORREKTUR: Die Funktion gibt jetzt Future<ItemInteraction?> zurück
  Future<ItemInteraction?> _showInteractionEditorDialog({ItemInteraction? existingInteraction, required ClueEditorModel model, required List<Item> allItems}) async {
    final isEditing = existingInteraction != null;
    String? selectedItemId = isEditing ? existingInteraction.itemId : null;
    final successContentController = TextEditingController(text: isEditing ? existingInteraction.successContent : '');
    final successDescriptionController = TextEditingController(text: isEditing ? existingInteraction.successDescription ?? '' : '');
    final failureMessageController = TextEditingController(text: isEditing ? existingInteraction.failureMessage ?? '' : '');
    String successContentType = isEditing ? existingInteraction.successContentType : 'image';

    // KORREKTUR: Das Ergebnis von showDialog wird in einer Variable gespeichert und zurückgegeben
    return await showDialog<ItemInteraction?>(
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
                      value: allItems.any((it) => it.id == selectedItemId) ? selectedItemId : null,
                      items: allItems.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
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
                    TextFormField(controller: successDescriptionController, decoration: const InputDecoration(labelText: 'Neue Beschreibung')),
                    const SizedBox(height: 24),
                    const Text('Ergebnis bei Misserfolg', style: TextStyle(fontWeight: FontWeight.bold)),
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
  }
}
