// lib/features/admin/widgets/station_editor_panel.dart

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
import 'clue_logic_section.dart';
import 'clue_riddle_section.dart';
import 'ai_image_generator_dialog.dart';
import '../../../core/services/ai_service.dart';
import 'ai_text_generator_dialog.dart';

class StationEditorPanel extends StatefulWidget {
  final Clue clue;
  final Hunt hunt;
  // NEU: Callbacks für die Kommunikation mit dem Parent-Widget
  final VoidCallback onChanged;
  final VoidCallback onSave;

  const StationEditorPanel({
    super.key,
    required this.clue,
    required this.hunt,
    required this.onChanged,
    required this.onSave,
  });

  @override
  State<StationEditorPanel> createState() => _StationEditorPanelState();
}

class _StationEditorPanelState extends State<StationEditorPanel> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _mediaService = EditorMediaService();
  final _aiService = AiService();
  
  bool _isRecording = false;
  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _mediaService.initializeRecorder();
    // Melde die onChanged-Methode als Listener beim Model an
    context.read<ClueEditorModel>().addListener(widget.onChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mediaService.dispose();
    // Wichtig: Listener wieder entfernen, um Speicherlecks zu vermeiden
    // Sicherstellen, dass das context.read im dispose sicher ist
    if (mounted) {
      context.read<ClueEditorModel>().removeListener(widget.onChanged);
    }
    super.dispose();
  }
  
  Future<void> _commitEdits() async {
    final model = context.read<ClueEditorModel>();
    final huntProvider = context.read<HuntProvider>();
    final desktopProvider = context.read<DesktopEditorProvider>();

    final oldCode = widget.clue.code;
    final updatedClue = model.clue;
    
    // Wir nutzen jetzt die neue, performantere Update-Methode
    huntProvider.updateClue(oldCode, updatedClue); 
    await huntProvider.saveChanges();

    desktopProvider.selectClue(updatedClue);
    
    // NEU: Signalisiert dem Parent, dass gespeichert wurde
    widget.onSave();
    
    if (mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Änderungen gespeichert.'), backgroundColor: Colors.green),
      );
    }
  }

  void _discardEdits() {
    final model = context.read<ClueEditorModel>();
    model.initialize(widget.hunt.clues[widget.clue.code] ?? widget.clue);
    widget.onSave(); // Setzt den Dirty-State zurück
  }
  
  Future<void> _pickMedia(String type, {ImageSource? source}) async {
    final newPath = await _mediaService.pickMedia(source ?? ImageSource.gallery, type);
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
  
  // ... weitere Callbacks für Logik und Rätsel ...

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const desktopBreakpoint = 720;

    final clueEditorModel = context.watch<ClueEditorModel>();
    final huntProvider = context.watch<HuntProvider>();
    final allItems = HuntRepository.defaultGlobalItems + huntProvider.hunt.items.values.toList();
    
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
            onPickGpsBackgroundImage: () {}, // TODO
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

