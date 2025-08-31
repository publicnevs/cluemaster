import 'dart:async';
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
import 'widgets/ai_text_generator_dialog.dart';
import 'widgets/clue_content_section.dart';
import 'widgets/clue_logic_section.dart';
import 'widgets/clue_riddle_section.dart';
import 'widgets/map_picker_screen.dart';
import 'package:clue_master/features/shared/widgets/app_button.dart';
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
  final _aiService = AiService();
  final _mediaService = EditorMediaService();
  final GlobalKey<ClueRiddleSectionState> _clueRiddleSectionKey =
      GlobalKey<ClueRiddleSectionState>();

  late TabController _tabController;
  late TextEditingController _nameController;
  late TextEditingController _codeController;
  late TextEditingController _nextClueCodeController;

  late TextEditingController _targetTimeController;
  late bool _allowRiddleSkips;

  bool _isRecording = false;
  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _mediaService.initializeRecorder();
    _nameController = TextEditingController();
    _codeController = TextEditingController();
    _nextClueCodeController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final editorModel = Provider.of<ClueEditorModel>(context, listen: false);
    _updateControllersFromModel(editorModel.clue);

    _targetTimeController = TextEditingController(
        text: widget.hunt.targetTimeInMinutes?.toString() ?? '');
    _allowRiddleSkips = widget.hunt.allowRiddleSkips;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _codeController.dispose();
    _nextClueCodeController.dispose();
    _mediaService.dispose();
    _targetTimeController.dispose();
    super.dispose();
  }

  void _updateControllersFromModel(Clue clue) {
    if (_nameController.text != (clue.name ?? '')) {
      _nameController.text = clue.name ?? '';
    }
    if (_codeController.text != clue.code) {
      _codeController.text = clue.code;
    }
    if (_nextClueCodeController.text != (clue.nextClueCode ?? '')) {
      _nextClueCodeController.text = clue.nextClueCode ?? '';
    }
  }

  void _save(ClueEditorModel model) {
    _updateModelFromControllers(model);
    if (_formKey.currentState!.validate()) {
      // This is the single point of truth for saving help texts.
      _clueRiddleSectionKey.currentState?.saveHelpTextsToModel();
      final updatedMap = {model.clue.code: model.clue};
      Navigator.pop(context, updatedMap);
    }
  }

  void _updateModelFromControllers(ClueEditorModel model) {
    model.updateName(_nameController.text);
    model.updateCode(_codeController.text);
    // The logic section now handles its own state, no need to pass nextClueCode here.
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
    final imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AiImageGeneratorDialog(
          aiService: _aiService,
          systemPrompt: widget.hunt.aiSystemPrompt,
        ),
        fullscreenDialog: true,
      ),
    );
    if (imagePath != null && mounted) {
      final newPath = 'file://$imagePath';
      model.updateContent(content: newPath);
    }
  }

  Future<void> _handleGenerateAiText(ClueEditorModel model) async {
    final effectiveArchetype =
        widget.hunt.archetype ?? AiPromptLibrary.defaultArchetype;
    final effectiveAgeGroup =
        widget.hunt.ageGroup ?? AiPromptLibrary.defaultAgeGroup;
    final effectiveModifiers = widget.hunt.selectedModifiers ?? [];

    final systemPrompt = AiPromptLibrary.generatePlainTextSystemPrompt(
      archetype: effectiveArchetype,
      ageGroup: effectiveAgeGroup,
      selectedModifiers: effectiveModifiers,
    );

    if (systemPrompt == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fehler beim Generieren des System-Prompts.'),
            backgroundColor: Colors.red),
      );
      return;
    }

    final generatedText = await showDialog<String>(
      context: context,
      builder: (_) => AiTextGeneratorDialog(
        aiService: _aiService,
        systemPrompt: systemPrompt,
        initialText: model.clue.content,
        aiLanguage: widget.hunt.aiLanguage,
        dialogTitle: 'KI-Inhalt generieren',
        generationPrompt:
            'Generiere einen atmosphärischen, beschreibenden Text für eine Station basierend auf:',
      ),
    );

    if (generatedText != null && mounted) {
      model.updateContent(content: generatedText);
    }
  }

  Future<void> _handleGenerateAiDescription(ClueEditorModel model) async {
    final effectiveArchetype =
        widget.hunt.archetype ?? AiPromptLibrary.defaultArchetype;
    final effectiveAgeGroup =
        widget.hunt.ageGroup ?? AiPromptLibrary.defaultAgeGroup;
    final effectiveModifiers = widget.hunt.selectedModifiers ?? [];

    final systemPrompt = AiPromptLibrary.generatePlainTextSystemPrompt(
      archetype: effectiveArchetype,
      ageGroup: effectiveAgeGroup,
      selectedModifiers: effectiveModifiers,
    );

    if (systemPrompt == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fehler beim Generieren des System-Prompts.'),
            backgroundColor: Colors.red),
      );
      return;
    }

    final generatedDescription = await showDialog<String>(
      context: context,
      builder: (_) => AiTextGeneratorDialog(
        aiService: _aiService,
        systemPrompt: systemPrompt,
        initialText: model.clue.description ?? '',
        aiLanguage: widget.hunt.aiLanguage,
        dialogTitle: 'KI-Beschreibung generieren',
        generationPrompt:
            'Generiere eine sehr kurze, ein bis zwei Sätze lange Zusammenfassung für eine Station basierend auf:',
      ),
    );

    if (generatedDescription != null && mounted) {
      model.updateContent(description: generatedDescription);
    }
  }

  Future<void> _pickLocationOnMap(ClueEditorModel model) async {
    final clue = model.clue;
    final result = await Navigator.push<MapPickerResult>(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          initialPoint: (clue.latitude != null && clue.longitude != null)
              ? LatLng(clue.latitude!, clue.longitude!)
              : null,
          initialRadius: clue.radius ?? 50.0,
        ),
      ),
    );
    if (result != null && mounted) {
      model.updateRiddleData({
        'latitude': result.point.latitude,
        'longitude': result.point.longitude,
        'radius': result.radius,
      });
    }
  }

  Future<void> _handleGetCurrentLocation(ClueEditorModel model) async {
    setState(() => _isFetchingLocation = true);
    try {
      final position = await _mediaService.getCurrentLocation();
      model.updateRiddleData({
        'latitude': position.latitude,
        'longitude': position.longitude,
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  Future<void> _handlePickMedia(String type, ClueEditorModel model,
      {ImageSource? source}) async {
    final newPath =
        await _mediaService.pickMedia(source ?? ImageSource.gallery, type);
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

  Future<void> _handleGenerateAiBackground(ClueEditorModel model) async {
    final imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AiImageGeneratorDialog(
          aiService: _aiService,
          systemPrompt: widget.hunt.aiSystemPrompt,
        ),
        fullscreenDialog: true,
      ),
    );
    if (imagePath != null && mounted) {
      final newPath = 'file://$imagePath';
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
      huntProvider.hunt.archetype,
      huntProvider.hunt.ageGroup,
      huntProvider.hunt.aiSystemPrompt,
      huntProvider.hunt.selectedModifiers,
      huntProvider.hunt.aiLanguage,
      huntProvider.hunt.themeId,
      huntProvider.hunt.hintsEnabled,
      huntProvider.hunt.hintDelayInSeconds,
      huntProvider.hunt.hintDeductsPoints,
      huntProvider.hunt.hintPointDeduction,
      huntProvider.hunt.briefingAudioContentPath,
      huntProvider.hunt.briefingAudioLoop,
      huntProvider.hunt.briefingAudioVolume,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClueEditorModel>(
      builder: (context, editorModel, child) {
        final huntProvider = Provider.of<HuntProvider>(context, listen: false);
        final allItems = [
          ...HuntRepository.defaultGlobalItems,
          ...huntProvider.hunt.items.values
        ];
        final combinedAllItems =
            {for (var item in allItems) item.id: item}.values.toList();
        final clue = editorModel.clue;

        return Scaffold(
          appBar: AppBar(
            title: Text(
                widget.codeToEdit != null ? 'Stationseditor' : 'Neue Station'),
            actions: [
              AppButton(
                onPressed: () => _testClue(clue),
                variant: AppButtonVariant.tertiary,
                tooltip: 'Station testen',
                size: AppButtonSize.small,
                child: const Icon(Icons.play_arrow),
              ),
              AppButton(
                onPressed: () => _save(editorModel),
                variant: AppButtonVariant.tertiary,
                tooltip: 'Speichern',
                size: AppButtonSize.small,
                child: const Icon(Icons.save),
              ),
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
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _codeController,
                              decoration: const InputDecoration(
                                labelText: 'Code',
                                isDense: true,
                              ),
                              validator: (value) {
                                final code = value?.trim() ?? '';
                                if (code.isEmpty)
                                  return 'Der Code ist ein Pflichtfeld.';
                                if (widget.codeToEdit == null &&
                                    widget.existingCodes.contains(code))
                                  return 'Dieser Code existiert bereits.';
                                if (widget.codeToEdit != null &&
                                    code != widget.codeToEdit &&
                                    widget.existingCodes.contains(code))
                                  return 'Dieser Code existiert bereits.';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (!clue.isFinalClue && !clue.isDecisionRiddle)
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _nextClueCodeController,
                                decoration: const InputDecoration(
                                  labelText: 'Nächster Code',
                                  hintText: 'z.B. ADLER3',
                                  isDense: true,
                                ),
                              ),
                            ),
                          if (!clue.isFinalClue && !clue.isDecisionRiddle)
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: DropdownButton<TransitionType>(
                                value: clue.transitionType,
                                onChanged: (TransitionType? newValue) {
                                  if (newValue != null) {
                                    // TODO: Use specific model method
                                  }
                                },
                                items: TransitionType.values
                                    .map((TransitionType type) {
                                  return DropdownMenuItem<TransitionType>(
                                    value: type,
                                    child: Text(_getTransitionTypeName(type),
                                        style: const TextStyle(fontSize: 12)),
                                  );
                                }).toList(),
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
                    Tab(
                        icon: Icon(Icons.wysiwyg_outlined, size: 20),
                        text: 'Inhalt'),
                    Tab(
                        icon: Icon(Icons.extension_outlined, size: 20),
                        text: 'Rätsel'),
                    Tab(
                        icon: Icon(Icons.alt_route_outlined, size: 20),
                        text: 'Logik'),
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
                            onPickMedia: (type, {source}) =>
                                _handlePickMedia(type, editorModel, source: source),
                            onToggleRecording: () =>
                                _handleToggleRecording(editorModel),
                            onGenerateAiImage: () =>
                                _handleGenerateAiImage(editorModel),
                            onGenerateAiText: () =>
                                _handleGenerateAiText(editorModel),
                            onGenerateAiDescription: () =>
                                _handleGenerateAiDescription(editorModel),
                            allItems: combinedAllItems,
                          ),
                          const SizedBox(height: 16),
                          _buildRequiredItemDropdown(editorModel, combinedAllItems),
                        ],
                      ),
                      ClueRiddleSection(
                        key: _clueRiddleSectionKey,
                        model: editorModel,
                        availableItems: combinedAllItems,
                        isFetchingLocation: _isFetchingLocation,
                        onPickLocationOnMap: () => _pickLocationOnMap(editorModel),
                        onGetCurrentLocation: () =>
                            _handleGetCurrentLocation(editorModel),
                        onPickGpsBackgroundImage: () =>
                            _handlePickGpsBackgroundImage(editorModel),
                        onGenerateAiImage: () =>
                            _handleGenerateAiBackground(editorModel),
                        allowRiddleSkips: _allowRiddleSkips,
                        onAllowRiddleSkipsChanged: (value) {
                          setState(() => _allowRiddleSkips = value ?? false);
                          _updateHuntSettings(huntProvider);
                        },
                      ),
                      ClueLogicSection(
                        model: editorModel,
                        allItems: combinedAllItems,
                        onAddItemInteraction: () async {
                          final newItem = await _showInteractionEditorDialog(
                              model: editorModel, allItems: combinedAllItems);
                          if (newItem != null) {
                            final updatedInteractions = [
                              ...editorModel.clue.itemInteractions,
                              newItem
                            ];
                            editorModel.updateItemInteractions(updatedInteractions);
                          }
                        },
                        onEditItemInteraction: (interaction) async {
                          final editedItem = await _showInteractionEditorDialog(
                              existingInteraction: interaction,
                              model: editorModel,
                              allItems: combinedAllItems);
                          if (editedItem != null) {
                            final index = editorModel.clue.itemInteractions
                                .indexWhere((i) => i.itemId == interaction.itemId);
                            if (index != -1) {
                              final updatedInteractions = [
                                ...editorModel.clue.itemInteractions
                              ];
                              updatedInteractions[index] = editedItem;
                              editorModel.updateItemInteractions(updatedInteractions);
                            }
                          }
                        },
                        onRemoveItemInteraction: (interaction) {
                          final updatedInteractions = editorModel
                              .clue.itemInteractions
                              .where((i) => i != interaction)
                              .toList();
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

  String _getTransitionTypeName(TransitionType type) {
    switch (type) {
      case TransitionType.manual:
        return 'Manuell';
      case TransitionType.animatedInput:
        return 'Animiert';
      case TransitionType.directJump:
        return 'Direkt';
    }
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
          initialValue: model.clue.requiredItemId,
          items: [
            const DropdownMenuItem(
                value: null, child: Text('Kein Item benötigt')),
            ...allItems.map((item) =>
                DropdownMenuItem(value: item.id, child: Text(item.name))),
          ],
          onChanged: (value) {
            // model.updateRequiredItemId(value);
          },
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  Future<ItemInteraction?> _showInteractionEditorDialog(
      {ItemInteraction? existingInteraction,
      required ClueEditorModel model,
      required List<Item> allItems}) async {
    final isEditing = existingInteraction != null;
    String? selectedItemId = isEditing ? existingInteraction.itemId : null;
    final successContentController =
        TextEditingController(text: isEditing ? existingInteraction.successContent : '');
    final successDescriptionController = TextEditingController(
        text: isEditing ? existingInteraction.successDescription ?? '' : '');
    final failureMessageController = TextEditingController(
        text: isEditing ? existingInteraction.failureMessage ?? '' : '');
    String successContentType =
        isEditing ? existingInteraction.successContentType : 'image';

    return showDialog<ItemInteraction?>(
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
                      initialValue: allItems.any((it) => it.id == selectedItemId)
                          ? selectedItemId
                          : null,
                      items: allItems
                          .map((item) => DropdownMenuItem(
                              value: item.id, child: Text(item.name)))
                          .toList(),
                      onChanged: (value) =>
                          setDialogState(() => selectedItemId = value),
                      decoration:
                          const InputDecoration(labelText: 'Auslöser-Item'),
                    ),
                    const SizedBox(height: 24),
                    const Text('Ergebnis bei Erfolg',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButtonFormField<String>(
                      initialValue: successContentType,
                      items: const [
                        DropdownMenuItem(
                            value: 'image', child: Text('Neues Bild')),
                        DropdownMenuItem(
                            value: 'text', child: Text('Neuer Text')),
                      ],
                      onChanged: (value) =>
                          setDialogState(() => successContentType = value!),
                      decoration:
                          const InputDecoration(labelText: 'Neuer Inhaltstyp'),
                    ),
                    if (successContentType == 'image')
                      Column(
                        children: [
                          TextFormField(
                              controller: successContentController,
                              readOnly: true,
                              decoration: const InputDecoration(
                                  labelText: 'Neuer Bildpfad')),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              AppButton(
                                  variant: AppButtonVariant.tertiary,
                                  tooltip: 'Galerie',
                                  child: const Icon(Icons.photo_library),
                                  onPressed: () async {
                                    final newPath = await _mediaService
                                        .pickMedia(ImageSource.gallery, 'image');
                                    if (newPath != null) {
                                      setDialogState(() =>
                                          successContentController.text = newPath);
                                    }
                                  }),
                              AppButton(
                                  variant: AppButtonVariant.tertiary,
                                  tooltip: 'Kamera',
                                  child: const Icon(Icons.camera_alt),
                                  onPressed: () async {
                                    final newPath = await _mediaService
                                        .pickMedia(ImageSource.camera, 'image');
                                    if (newPath != null) {
                                      setDialogState(() =>
                                          successContentController.text = newPath);
                                    }
                                  }),
                              AppButton(
                                  variant: AppButtonVariant.tertiary,
                                  tooltip: 'KI-Bild erstellen',
                                  child: const Icon(Icons.auto_awesome),
                                  onPressed: () async {
                                    final imagePath = await showDialog<String>(
                                        context: context,
                                        builder: (_) => AiImageGeneratorDialog(
                                            aiService: _aiService));
                                    if (imagePath != null) {
                                      setDialogState(() =>
                                          successContentController.text =
                                              'file://$imagePath');
                                    }
                                  }),
                            ],
                          )
                        ],
                      )
                    else
                      TextFormField(
                          controller: successContentController,
                          decoration: const InputDecoration(labelText: 'Neuer Text')),
                    TextFormField(
                        controller: successDescriptionController,
                        decoration:
                            const InputDecoration(labelText: 'Neue Beschreibung')),
                    const SizedBox(height: 24),
                    const Text('Ergebnis bei Misserfolg',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    TextFormField(
                        controller: failureMessageController,
                        decoration:
                            const InputDecoration(labelText: 'Fehlermeldung')),
                  ],
                ),
              ),
              actions: [
                AppButton(
                  variant: AppButtonVariant.tertiary,
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Abbrechen'),
                ),
                AppButton(
                  onPressed: () {
                    if (selectedItemId == null ||
                        successContentController.text.isEmpty) {
                      return;
                    }
                    final newInteraction = ItemInteraction(
                      itemId: selectedItemId!,
                      successContent: successContentController.text,
                      successContentType: successContentType,
                      failureMessage: failureMessageController.text.trim().isEmpty
                          ? null
                          : failureMessageController.text.trim(),
                      successDescription:
                          successDescriptionController.text.trim().isEmpty
                              ? null
                              : successDescriptionController.text.trim(),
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