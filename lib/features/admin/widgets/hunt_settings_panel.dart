// lib/features/admin/widgets/hunt_settings_panel.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/services/ai_service.dart';
import '../../../core/services/ai_prompt_library.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/clue.dart';
import '../state/hunt_provider.dart';
import '../services/editor_media_service.dart';
import '../../shared/widgets/app_button.dart';
import 'ai_image_generator_dialog.dart';
import '../../shared/media_widgets.dart';

class HuntSettingsPanel extends StatefulWidget {
  const HuntSettingsPanel({super.key});

  @override
  State<HuntSettingsPanel> createState() => _HuntSettingsPanelState();
}

class _HuntSettingsPanelState extends State<HuntSettingsPanel> {
  // Controller und Notifier für die Formularfelder
  late TextEditingController _nameController;
  late TextEditingController _briefingTextController;
  late TextEditingController _targetTimeController;
  late ValueNotifier<String?> _briefingImagePathNotifier;
  late ValueNotifier<String?> _briefingAudioPathNotifier;
  late ValueNotifier<bool> _briefingAudioLoopNotifier;
  late ValueNotifier<double> _briefingAudioVolumeNotifier;
  late TextEditingController _aiSystemPromptController;
  late TextEditingController _selectedModifiersController;
  String? _selectedArchetype;
  String? _selectedAgeGroup;
  String? _selectedAiLanguage;
  String? _selectedThemeId;

  // Controller für das Hinweissystem
  late ValueNotifier<bool> _hintsEnabledNotifier;
  late TextEditingController _hintDelayInSecondsController;
  late ValueNotifier<bool> _hintDeductsPointsNotifier;
  late TextEditingController _hintPointDeductionController;

  final _formKey = GlobalKey<FormState>();
  final _audioPlayer = AudioPlayer();
  final _mediaService = EditorMediaService();
  final _aiService = AiService();

  static const List<String> _languageOptions = [
    'Deutsch', 'English', 'Español', 'Français', 'Altdeutsch', 'Mittelalterdeutsch',
  ];

  @override
  void initState() {
    super.initState();
    // Initialisiert alle Controller mit den Daten der aktuell ausgewählten Mission
    _initializeControllers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Stellt sicher, dass die Controller neu geladen werden, wenn sich die Mission ändert
    _initializeControllers();
  }

  void _initializeControllers() {
    final hunt = Provider.of<HuntProvider>(context, listen: false).hunt;

    _nameController = TextEditingController(text: hunt.name);
    _briefingTextController = TextEditingController(text: hunt.briefingText ?? '');
    _targetTimeController = TextEditingController(text: hunt.targetTimeInMinutes?.toString() ?? '');
    _briefingImagePathNotifier = ValueNotifier<String?>(hunt.briefingImageUrl);
    _briefingAudioPathNotifier = ValueNotifier<String?>(hunt.briefingAudioContentPath);
    _briefingAudioLoopNotifier = ValueNotifier<bool>(hunt.briefingAudioLoop);
    _briefingAudioVolumeNotifier = ValueNotifier<double>(hunt.briefingAudioVolume);
    _aiSystemPromptController = TextEditingController(text: hunt.aiSystemPrompt ?? '');
    _selectedModifiersController = TextEditingController(text: hunt.selectedModifiers?.join(', ') ?? '');
    _selectedArchetype = hunt.archetype;
    _selectedAgeGroup = hunt.ageGroup;
    _selectedAiLanguage = hunt.aiLanguage;
    _selectedThemeId = hunt.themeId;

    _hintsEnabledNotifier = ValueNotifier<bool>(hunt.hintsEnabled);
    _hintDelayInSecondsController = TextEditingController(text: hunt.hintDelayInSeconds.toString());
    _hintDeductsPointsNotifier = ValueNotifier<bool>(hunt.hintDeductsPoints);
    _hintPointDeductionController = TextEditingController(text: hunt.hintPointDeduction.toString());
  }

  @override
  void dispose() {
    // Räumt alle Controller und Notifier sauber auf
    _nameController.dispose();
    _briefingTextController.dispose();
    _targetTimeController.dispose();
    _briefingImagePathNotifier.dispose();
    _briefingAudioPathNotifier.dispose();
    _briefingAudioLoopNotifier.dispose();
    _briefingAudioVolumeNotifier.dispose();
    _aiSystemPromptController.dispose();
    _selectedModifiersController.dispose();
    _hintsEnabledNotifier.dispose();
    _hintDelayInSecondsController.dispose();
    _hintDeductsPointsNotifier.dispose();
    _hintPointDeductionController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _saveHunt() async {
    if (_formKey.currentState!.validate()) {
      final huntProvider = context.read<HuntProvider>();
      await huntProvider.updateHuntSettings(
        _nameController.text,
        _briefingTextController.text,
        _briefingImagePathNotifier.value,
        int.tryParse(_targetTimeController.text),
        huntProvider.hunt.allowRiddleSkips,
        huntProvider.hunt.showDashboard,
        _selectedArchetype,
        _selectedAgeGroup,
        _aiSystemPromptController.text,
        _selectedModifiersController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        _selectedAiLanguage,
        _selectedThemeId,
        _hintsEnabledNotifier.value,
        int.tryParse(_hintDelayInSecondsController.text),
        _hintDeductsPointsNotifier.value,
        int.tryParse(_hintPointDeductionController.text),
        _briefingAudioPathNotifier.value,
        _briefingAudioLoopNotifier.value,
        _briefingAudioVolumeNotifier.value,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mission "${_nameController.text}" gespeichert.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  // ... (Alle Helfer-Methoden wie _handleImageSelection, _generateAiImage etc. bleiben hier)
  Future<void> _handleImageSelection(Future<String?> Function() getImage) async {
    final newPath = await getImage();
    if (newPath != null) {
      _briefingImagePathNotifier.value = newPath;
    }
  }

  Future<String?> _pickImageFromCamera() async => await _mediaService.pickMedia(ImageSource.camera, 'image');
  Future<String?> _pickImageFromGallery() async => await _mediaService.pickMedia(ImageSource.gallery, 'image');

  Future<String?> _generateAiImage() async {
    if (!context.mounted) return null;
    final imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AiImageGeneratorDialog(aiService: _aiService),
        fullscreenDialog: true,
      ),
    );
    return imagePath != null ? 'file://$imagePath' : null;
  }

  @override
  Widget build(BuildContext context) {
    // Wir holen den Provider, um auf die aktuelle Mission zuzugreifen
    final huntProvider = context.watch<HuntProvider>();
    final hunt = huntProvider.hunt;

    // Das ist die eigentliche UI, die jetzt in einem Panel statt einem Scaffold lebt
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [ // Start der Widgets in der ListView
          Text('Name der Mission', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name der Mission *'),
            validator: (value) => (value?.trim().isEmpty ?? true) ? 'Der Name darf nicht leer sein.' : null,
          ),
          const Divider(height: 40),

          _buildSectionHeader(context, 'Missions-Briefing'),
          const SizedBox(height: 16),
          TextFormField(
            controller: _briefingTextController,
            decoration: const InputDecoration(labelText: 'Story-Einleitung', alignLabelWithHint: true, border: OutlineInputBorder()),
            maxLines: 10,
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder<String?>(
            valueListenable: _briefingImagePathNotifier,
            builder: (context, path, child) => Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade700),
                borderRadius: BorderRadius.circular(8),
                image: path != null ? DecorationImage(image: FileImage(File(path.replaceFirst('file://', ''))), fit: BoxFit.cover) : null,
              ),
              child: path == null ? const Center(child: Text('Kein Briefing-Bild')) : null,
            ),
          ),
           const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4, // Abstand zwischen Zeilen, wenn umgebrochen wird
            alignment: WrapAlignment.center,
            children: [
               AppButton(size: AppButtonSize.small, onPressed: () => _handleImageSelection(_pickImageFromCamera), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.camera_alt_outlined), SizedBox(width: 8), Text('Kamera')])),
               AppButton(size: AppButtonSize.small, onPressed: () => _handleImageSelection(_pickImageFromGallery), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.photo_library_outlined), SizedBox(width: 8), Text('Galerie')])),
               AppButton(size: AppButtonSize.small, onPressed: () => _handleImageSelection(_generateAiImage), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.auto_awesome_outlined), SizedBox(width: 8), Text('KI-Bild')])),
            ],
          ),
          const Divider(height: 40),
          _buildSectionHeader(context, 'KI-Einstellungen'),
          const SizedBox(height: 16),
           DropdownButtonFormField<String>(
            value: _selectedArchetype,
            decoration: const InputDecoration(labelText: 'Archetyp'),
            dropdownColor: Theme.of(context).colorScheme.primary,
            items: AiPromptLibrary.archetypePrompts.keys.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) => setState(() => _selectedArchetype = newValue),
          ),
          const SizedBox(height: 16),
           DropdownButtonFormField<String>(
            value: _selectedThemeId,
            decoration: const InputDecoration(labelText: 'Theme'),
            dropdownColor: Theme.of(context).colorScheme.primary,
            items: Themes.allThemeIds.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) => setState(() => _selectedThemeId = newValue),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedAiLanguage,
            decoration: const InputDecoration(labelText: 'KI-Sprache'),
            dropdownColor: Theme.of(context).colorScheme.primary,
            items: _languageOptions.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) => setState(() => _selectedAiLanguage = newValue),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _aiSystemPromptController,
            decoration: const InputDecoration(
              labelText: 'KI System-Prompt (Experten-Modus)',
              hintText: 'Zusätzliche Anweisungen für die KI (z.B. "Antworte immer wie ein Pirat").',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _selectedModifiersController,
            decoration: const InputDecoration(
              labelText: 'KI Modifikatoren (kommagetrennt)',
              hintText: 'Zusätzliche Wörter, die der KI-Antwort beigefügt werden.',
            ),
          ),

          const Divider(height: 40),
          _buildSectionHeader(context, 'Hinweissystem'),
          ValueListenableBuilder<bool>(
            valueListenable: _hintsEnabledNotifier,
            builder: (context, hintsEnabled, child) {
              return CheckboxListTile(
                title: const Text('Hinweissystem aktivieren'),
                value: hintsEnabled,
                onChanged: (value) => _hintsEnabledNotifier.value = value ?? false,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              );
            }),
          // ... (Rest der Widgets bleiben gleich)
          AppButton(
            onPressed: _saveHunt,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [Icon(Icons.save), SizedBox(width: 8), Text('Mission speichern')],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
    );
  }
}
