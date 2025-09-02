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
import 'clue_content_section.dart';
import 'clue_logic_section.dart';
import 'clue_riddle_section.dart';
// Note: Some of the following dialogs/services might need to be created/refactored later
// For now, we stub them to get the panel working.
import 'ai_image_generator_dialog.dart';
import '../../../core/services/ai_service.dart';
import 'ai_text_generator_dialog.dart';
import '../../../core/services/ai_prompt_library.dart';


class StationEditorPanel extends StatefulWidget {
  final Clue clue;
  final Hunt hunt;

  const StationEditorPanel({
    super.key,
    required this.clue,
    required this.hunt,
  });

  @override
  State<StationEditorPanel> createState() => _StationEditorPanelState();
}

// NEU: mit SingleTickerProviderStateMixin für den TabController auf Mobilgeräten
class _StationEditorPanelState extends State<StationEditorPanel> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _mediaService = EditorMediaService();
  final _aiService = AiService();
  
  // Wir verwalten hier den Zustand für Audio-Aufnahmen etc.
  bool _isRecording = false;
  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _mediaService.initializeRecorder();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mediaService.dispose();
    super.dispose();
  }
  
  // --- Callback-Methoden für die Sektions-Widgets ---

  Future<void> _pickMedia(String type, {ImageSource? source}) async {
    // Für Desktop verwenden wir immer den File Picker, daher ist die source irrelevant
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
    // Wir holen uns die Bildschirmbreite, um die Ansicht zu bestimmen
    final screenWidth = MediaQuery.of(context).size.width;
    const desktopBreakpoint = 720; // Ab dieser Breite gilt die Ansicht als "Desktop"

    // Wir holen uns die Provider, die von den Sektions-Widgets benötigt werden
    final clueEditorModel = context.watch<ClueEditorModel>();
    final huntProvider = context.watch<HuntProvider>();
    final allItems = HuntRepository.defaultGlobalItems + huntProvider.hunt.items.values.toList();
    
    // Die drei Sektionen als wiederverwendbare Widgets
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

    // KERNLOGIK: Entscheide basierend auf der Breite, welche Ansicht gezeigt wird
    if (screenWidth > desktopBreakpoint) {
      // --- DESKTOP-ANSICHT ---
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(context, 'Inhalt'),
          contentSection,
          const Divider(height: 48, thickness: 1),
          _buildSectionHeader(context, 'Rätsel'),
          riddleSection,
          const Divider(height: 48, thickness: 1),
          _buildSectionHeader(context, 'Logik & Belohnungen'),
          logicSection,
        ],
      );
    } else {
      // --- MOBILE-ANSICHT ---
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
                contentSection,
                riddleSection,
                logicSection,
              ],
            ),
          ),
        ],
      );
    }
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