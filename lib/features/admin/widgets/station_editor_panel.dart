// lib/features/admin/widgets/station_editor_panel.dart

import 'package:clue_master/data/models/library_component.dart';
import 'package:clue_master/features/admin/widgets/add_to_library_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';
import '../../../data/repositories/hunt_repository.dart';
import '../state/clue_editor_model.dart';
import '../state/hunt_provider.dart';
import '../services/editor_media_service.dart';
import '../state/desktop_editor_provider.dart';
import 'clue_basic_info_section.dart';
import 'clue_content_section.dart';
import '../clue_test_screen.dart';
import 'clue_logic_section.dart';
import 'clue_riddle_section.dart';
import 'ai_image_generator_dialog.dart';
import '../../../core/services/ai_service.dart';

class StationEditorPanel extends StatefulWidget {
  final Clue clue;
  final Hunt hunt;
  final VoidCallback? onChanged;
  final VoidCallback? onSave;

  const StationEditorPanel({
    super.key,
    required this.clue,
    required this.hunt,
    this.onChanged,
    this.onSave,
  });

  @override
  State<StationEditorPanel> createState() => _StationEditorPanelState();
}

class _StationEditorPanelState extends State<StationEditorPanel> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _mediaService = EditorMediaService();
  final _aiService = AiService();
  
  late Clue _originalClue;

  bool _isRecording = false;
  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _mediaService.initializeRecorder();
    _originalClue = Clue.fromJson(widget.clue.code, widget.clue.toJson());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mediaService.dispose();
    super.dispose();
  }
  
  Future<void> _commitEdits() async {
    final model = context.read<ClueEditorModel>();
    final huntProvider = context.read<HuntProvider>();
    final desktopProvider = context.read<DesktopEditorProvider>();

    final oldCode = _originalClue.code;
    final updatedClue = model.clue;
    
    huntProvider.updateClue(oldCode, updatedClue); 
    await huntProvider.saveChanges();

    desktopProvider.selectClue(updatedClue);
    
    setState(() {
      _originalClue = Clue.fromJson(updatedClue.code, updatedClue.toJson());
    });
    
    if (mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Änderungen gespeichert.'), backgroundColor: Colors.green),
      );
    }
  }

  void _discardEdits() {
    final model = context.read<ClueEditorModel>();
    model.initialize(_originalClue); 
    if(mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Änderungen verworfen.')),
      );
    }
  }
  
  Future<void> _pickMedia(String type, {ImageSource? source}) async {
    final newPath = await _mediaService.pickMedia(
      source ?? ImageSource.gallery, type, huntName: widget.hunt.name
    );
    if (newPath != null) {
      context.read<ClueEditorModel>().updateContent(content: newPath);
    }
  }

  Future<void> _generateAiImage() async {
    if (!context.mounted) return;
    final imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AiImageGeneratorDialog(aiService: _aiService),
        fullscreenDialog: true,
      ),
    );
    if (imagePath != null) {
      context.read<ClueEditorModel>().updateContent(content: 'file://$imagePath');
    }
  }

  // NEUE METHODE
  Future<void> _addToLibrary() async {
    final model = context.read<ClueEditorModel>();
    final success = await showDialog<bool>(
      context: context,
      builder: (_) => AddToLibraryDialog(
        type: LibraryComponentType.station,
        componentData: model.clue.toJson(),
        initialDisplayName: model.clue.name ?? model.clue.code,
      ),
    );

    if (success == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Station erfolgreich zur Bibliothek hinzugefügt!'), backgroundColor: Colors.green),
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const desktopBreakpoint = 720;

    final clueEditorModel = context.watch<ClueEditorModel>();
    final huntProvider = context.watch<HuntProvider>();
    final allItems = HuntRepository.defaultGlobalItems + huntProvider.hunt.items.values.toList();
    
    final canUndo = huntProvider.commandHistory.canUndo;
    final canRedo = huntProvider.commandHistory.canRedo;

    final codeController = TextEditingController(text: clueEditorModel.clue.code);
    codeController.addListener(() {
      clueEditorModel.updateCode(codeController.text);
    });

    final basicInfoSection = ClueBasicInfoSection(
      codeController: codeController,
      codeToEdit: widget.clue.code,
      existingCodes: huntProvider.hunt.clues.keys.toList(),
      selectedRequiredItemId: clueEditorModel.clue.requiredItemId,
      availableItems: allItems,
      onRequiredItemChanged: (id) => clueEditorModel.updateRequiredItemId(id),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Station: ${clueEditorModel.clue.name ?? clueEditorModel.clue.code}'),
        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
        actions: [
          IconButton(
            icon: const Icon(Icons.library_add_outlined),
            tooltip: 'Zur Bibliothek hinzufügen',
            onPressed: _addToLibrary,
          ),
          const VerticalDivider(width: 8, indent: 12, endIndent: 12),
          IconButton(
            icon: const Icon(Icons.undo),
            tooltip: 'Rückgängig',
            onPressed: canUndo ? huntProvider.undo : null,
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            tooltip: 'Wiederholen',
            onPressed: canRedo ? huntProvider.redo : null,
          ),
          const VerticalDivider(width: 8, indent: 12, endIndent: 12),
          IconButton(
            icon: const Icon(Icons.play_circle_outline),
            tooltip: 'Vorschau',
            onPressed: () {
              final model = context.read<ClueEditorModel>();
              final huntProvider = context.read<HuntProvider>();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ClueTestScreen(
                    hunt: huntProvider.hunt,
                    clue: model.clue,
                  ),
                ),
              );
            },
          ),
          TextButton.icon(onPressed: _discardEdits, icon: const Icon(Icons.undo), label: const Text('Verwerfen')),
          const SizedBox(width: 8),
          FilledButton.icon(onPressed: _commitEdits, icon: const Icon(Icons.save), label: const Text('Speichern')),
          const SizedBox(width: 16),
        ],
      ),
      body: Builder(
        builder: (context) {
          final contentSection = ClueContentSection(
            model: clueEditorModel,
            isRecording: _isRecording,
            onPickMedia: _pickMedia,
            onToggleRecording: () {}, // TODO
            onGenerateAiImage: _generateAiImage,
            onGenerateAiText: () {}, // TODO
            onGenerateAiDescription: () {}, // TODO
            allItems: allItems,
            isFetchingLocation: _isFetchingLocation,
          );
          final riddleSection = ClueRiddleSection(
            model: clueEditorModel,
            availableItems: allItems,
            onPickGpsBackgroundImage: () async {
              final newPath = await _mediaService.pickGpsBackgroundImage(huntName: widget.hunt.name);
              if (newPath != null) {
                clueEditorModel.updateRiddleData({'backgroundImagePath': newPath});
              }
            },
            onGenerateAiImage: _generateAiImage,
            allowRiddleSkips: clueEditorModel.clue.allowRiddleSkip,
            onAllowRiddleSkipsChanged: (value) {
              clueEditorModel.updateRiddleData({'allowRiddleSkip': value ?? false});
            },
          );
          final logicSection = ClueLogicSection(
            model: clueEditorModel,
            allItems: allItems,
            onAddItemInteraction: () {}, // TODO
            onEditItemInteraction: (interaction) {}, // TODO
            onRemoveItemInteraction: (interaction) {}, // TODO
            isFetchingLocation: _isFetchingLocation,
          );
          if (screenWidth > desktopBreakpoint) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildSectionHeader(context, 'Stammdaten'),
                      basicInfoSection,
                      const Divider(height: 48, thickness: 1),
                      _buildSectionHeader(context, 'Inhalt'),
                      contentSection,
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildSectionHeader(context, 'Rätsel'),
                      riddleSection,
                      const Divider(height: 48, thickness: 1),
                      _buildSectionHeader(context, 'Logik & Belohnungen'),
                      logicSection,
                    ],
                  ),
                ),
              ],
            );
          }
      return Column(
        children: [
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
                ListView(padding: const EdgeInsets.all(16), children: [basicInfoSection, const SizedBox(height: 24), contentSection]),
                ListView(padding: const EdgeInsets.all(16), children: [riddleSection]),
                ListView(padding: const EdgeInsets.all(16), children: [logicSection]),
              ],
            ),
          ),
        ],
      );
    },
   ),
  );
 }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    );
  }
}
