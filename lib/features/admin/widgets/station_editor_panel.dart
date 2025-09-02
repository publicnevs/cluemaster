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
  
  // WICHTIG: Controller als Instanzvariable, damit er nicht bei jedem Rebuild neu erstellt wird
  late final TextEditingController _codeController;
  
  // Wir verwalten hier den Zustand für Audio-Aufnahmen etc.
  bool _isRecording = false;
  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _mediaService.initializeRecorder();
    
    // Controller nur einmal initialisieren
    _codeController = TextEditingController(
      text: context.read<ClueEditorModel>().clue.code,
    );
    
    // Listener hinzufügen
    _codeController.addListener(_onCodeChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mediaService.dispose();
    _codeController.dispose(); // Controller ordnungsgemäß freigeben
    super.dispose();
  }

  // Separate Methode für Code-Änderungen
  void _onCodeChanged() {
    final newCode = _codeController.text;
    final currentCode = context.read<ClueEditorModel>().clue.code;
    
    // Nur aktualisieren wenn sich der Code tatsächlich geändert hat
    if (newCode != currentCode) {
      context.read<ClueEditorModel>().updateCode(newCode);
    }
  }
  
  Future<void> _commitEdits() async {
    final model = context.read<ClueEditorModel>();
    final huntProvider = context.read<HuntProvider>();
    final desktopProvider = context.read<DesktopEditorProvider>();

    final oldCode = widget.clue.code;
    final updatedClue = model.clue;
    
    huntProvider.updateClue(oldCode, {updatedClue.code: updatedClue});
    await huntProvider.saveChanges();

    // Wichtig: Auswahl auf die aktualisierte Station setzen,
    // falls sich der Code geändert hat.
    desktopProvider.selectClue(updatedClue);
  }

  void _discardEdits() {
    final model = context.read<ClueEditorModel>();
    final originalClue = widget.hunt.clues[widget.clue.code] ?? widget.clue;
    model.initialize(originalClue);
    
    // Controller-Text zurücksetzen ohne Listener zu triggern
    _codeController.removeListener(_onCodeChanged);
    _codeController.text = originalClue.code;
    _codeController.addListener(_onCodeChanged);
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
    
    // Controller-Text synchronisieren, falls sich das Model extern geändert hat
    if (_codeController.text != clueEditorModel.clue.code) {
      _codeController.removeListener(_onCodeChanged);
      _codeController.text = clueEditorModel.clue.code;
      _codeController.addListener(_onCodeChanged);
    }

    // Für die Basic Info Section - verwende den persistenten Controller
    final basicInfoSection = ClueBasicInfoSection(
      codeController: _codeController,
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
          if (screenWidth > desktopBreakpoint) {
            // --- NEUE DESKTOP-ANSICHT MIT ZWEI SPALTEN ---
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- SPALTE 1 (Stammdaten & Inhalt) ---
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
                // --- SPALTE 2 (Rätsel & Logik) ---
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
      // --- MOBILE-ANSICHT (bleibt unverändert) ---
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
                // Für Mobile-Ansicht packen wir jede Sektion in einen eigenen ListView,
                // damit sie unabhängig scrollbar sind.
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