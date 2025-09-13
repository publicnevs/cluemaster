// lib/features/admin/admin_hunt_settings_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:clue_master/features/shared/media_widgets.dart';
import 'package:clue_master/data/models/clue.dart'; // Added for MediaOptions

import '../../core/services/ai_service.dart';
import '../../core/services/ai_prompt_library.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/clue.dart';
import 'state/hunt_provider.dart';
import 'services/editor_media_service.dart';
import 'package:clue_master/features/shared/widgets/app_button.dart';
import 'widgets/ai_image_generator_dialog.dart';
import 'package:clue_master/utils/uri_path_helper.dart';

class AdminHuntSettingsScreen extends StatefulWidget {
  final bool isWorkingCopy;

  const AdminHuntSettingsScreen({
    super.key,
    this.isWorkingCopy = false,
  });

  @override
  State<AdminHuntSettingsScreen> createState() => _AdminHuntSettingsScreenState();
}

class _AdminHuntSettingsScreenState extends State<AdminHuntSettingsScreen> {
  late TextEditingController _displayNameController;
  late TextEditingController _aiSystemPromptController;
  late TextEditingController _selectedModifiersController;
  String? _selectedArchetype;
  String? _selectedAgeGroup;
  String? _selectedAiLanguage;
  String? _selectedThemeId;

  late ValueNotifier<bool> _hintsEnabledNotifier;
  late TextEditingController _hintDelayInSecondsController;
  late ValueNotifier<bool> _hintDeductsPointsNotifier;
  late TextEditingController _hintPointDeductionController;

  late GlobalKey<FormState> _formKey;
  late TextEditingController _briefingTextController;
  late TextEditingController _targetTimeController;
  late ValueNotifier<String?> _briefingImagePathNotifier;
  late ValueNotifier<String?> _briefingAudioPathNotifier;
  late ValueNotifier<bool> _briefingAudioLoopNotifier;
  late ValueNotifier<double> _briefingAudioVolumeNotifier;

  late final EditorMediaService _mediaService;
  late final AiService _aiService;

  static const List<String> _languageOptions = [
    'Deutsch',
    'English',
    'Español',
    'Français',
    'Altdeutsch',
    'Mittelalterdeutsch',
  ];

  @override
  void initState() {
    super.initState();
    final hunt = Provider.of<HuntProvider>(context, listen: false).hunt;
    debugPrint('AdminHuntSettingsScreen initState: Hunt Name: ${hunt.name}, HashCode: ${hunt.hashCode}');
    
    _displayNameController = TextEditingController(text: hunt.displayName ?? hunt.name);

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

    _formKey = GlobalKey<FormState>();
    _briefingTextController = TextEditingController(text: hunt.briefingText ?? '');
    _targetTimeController = TextEditingController(text: hunt.targetTimeInMinutes?.toString() ?? '');
    _briefingImagePathNotifier = ValueNotifier<String?>(hunt.briefingImageUrl);
    _briefingAudioPathNotifier = ValueNotifier<String?>(hunt.briefingAudioContentPath);
    _briefingAudioLoopNotifier = ValueNotifier<bool>(hunt.briefingAudioLoop);
    _briefingAudioVolumeNotifier = ValueNotifier<double>(hunt.briefingAudioVolume);

    _mediaService = EditorMediaService();
    _aiService = AiService();
  }

  @override
  void dispose() {
    debugPrint('AdminHuntSettingsScreen dispose');
    _displayNameController.dispose();
    _aiSystemPromptController.dispose();
    _selectedModifiersController.dispose();
    _briefingTextController.dispose();
    _targetTimeController.dispose();
    _briefingImagePathNotifier.dispose();
    _briefingAudioPathNotifier.dispose();
    _briefingAudioLoopNotifier.dispose();
    _briefingAudioVolumeNotifier.dispose();
    _hintsEnabledNotifier.dispose();
    _hintDelayInSecondsController.dispose();
    _hintDeductsPointsNotifier.dispose();
    _hintPointDeductionController.dispose();
    super.dispose();
  }

  Future<void> _saveHunt(HuntProvider huntProvider) async {
    if (_formKey.currentState!.validate()) {
            await huntProvider.updateHuntSettings(
        huntProvider.hunt.name, // Feste ID
        _displayNameController.text, // Editierbarer Anzeigename
        _briefingTextController.text,
        _briefingImagePathNotifier.value,
        int.tryParse(_targetTimeController.text) ?? 0,
        huntProvider.hunt.allowRiddleSkips,
        huntProvider.hunt.showDashboard,
        _selectedArchetype,
        _selectedAgeGroup,
        _aiSystemPromptController.text,
        _selectedModifiersController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        _selectedAiLanguage,
        _selectedThemeId,
        _hintsEnabledNotifier.value,
        int.tryParse(_hintDelayInSecondsController.text) ?? 90,
        _hintDeductsPointsNotifier.value,
        int.tryParse(_hintPointDeductionController.text) ?? 5,
        _briefingAudioPathNotifier.value,
        _briefingAudioLoopNotifier.value,
        _briefingAudioVolumeNotifier.value,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mission "${_displayNameController.text}" gespeichert.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _handleImageSelection(Future<String?> Function() getImage) async {
    final newPath = await getImage();
    if (newPath != null) {
      _briefingImagePathNotifier.value = newPath;
    }
  }

  Future<String?> _pickImageFromCamera() async {
    final huntName = context.read<HuntProvider>().hunt.name;
    return await _mediaService.pickMedia(ImageSource.camera, 'image', huntName: huntName);
  }

  Future<String?> _pickImageFromGallery() async {
    final huntName = context.read<HuntProvider>().hunt.name;
    return await _mediaService.pickMedia(ImageSource.gallery, 'image', huntName: huntName);
  }

  Future<String?> _generateAiImage() async {
    if (!context.mounted) return null;
    final imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AiImageGeneratorDialog(aiService: _aiService),
        fullscreenDialog: true,
      ),
    );
    if (imagePath != null) {
      return 'file://$imagePath';
    }
    return null;
  }

  Widget _buildThemePreviewCard() {
    final previewTheme = Themes.fromThemeId(_selectedThemeId);
    final themeData = previewTheme.toThemeData();

    return Theme(
      data: themeData,
      child: Builder(
        builder: (context) {
          final cardColor = Theme.of(context).cardColor;
          final onSurfaceColor = Theme.of(context).colorScheme.onSurface;
          
          return Card(
            margin: const EdgeInsets.only(top: 16.0),
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme-Vorschau',
                    style: TextStyle(fontWeight: FontWeight.bold, color: onSurfaceColor),
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Icon(Icons.flag, color: onSurfaceColor),
                          const SizedBox(height: 4),
                          Text('Text', style: TextStyle(color: onSurfaceColor)),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        child: const Text('Button'),
                      ),
                      const CircleAvatar(
                        child: Icon(Icons.person),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final huntProvider = Provider.of<HuntProvider>(context);
    final hunt = huntProvider.hunt;
    debugPrint('AdminHuntSettingsScreen build: Hunt Name: ${hunt.name}, HashCode: ${hunt.hashCode}');

    return Scaffold(
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Name der Mission',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: hunt.name,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Interne ID (nicht änderbar)',
                filled: false,
                border: InputBorder.none,
                helperText: 'Wird für Dateinamen und Server-Kommunikation verwendet.',
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _displayNameController,
              decoration: const InputDecoration(
                labelText: 'Anzeigename der Mission *',
                hintText: 'z.B. Schatzsuche im Park',
              ),
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) {
                  return 'Der Anzeigename darf nicht leer sein.';
                }
                return null;
              },
            ),
            const Divider(height: 40),
            Text('Missions-Briefing',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _briefingTextController,
                    decoration: const InputDecoration(
                      labelText: 'Story-Einleitung',
                      hintText: 'Agent 00Sven, Ihre Mission...',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 10,
                  ),
                ),
                const SizedBox(width: 8),
                Builder(
                  builder: (innerContext) {
                    return AppButton(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(innerContext);
                        messenger.showSnackBar(const SnackBar(
                          content: Row(
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(width: 16),
                              Text('KI generiert Text...'),
                            ],
                          ),
                          duration: Duration(days: 1),
                        ));

                        if (!innerContext.mounted) return;
                        try {
                          final currentBriefingText = _briefingTextController.text;
                          final effectiveArchetype = hunt.archetype ?? AiPromptLibrary.defaultArchetype;
                          final effectiveAgeGroup = hunt.ageGroup ?? AiPromptLibrary.defaultAgeGroup;
                          final effectiveModifiers = hunt.selectedModifiers ?? [];

                          final systemPrompt = AiPromptLibrary.generateBriefingSystemPrompt(
                            archetype: effectiveArchetype,
                            ageGroup: effectiveAgeGroup,
                            selectedModifiers: effectiveModifiers,
                          );

                          final generatedText = await _aiService.generateMissionWithAi(
                            currentBriefingText.isEmpty ? "Generiere eine kurze Story-Einleitung für eine Mission." : "Generiere eine kurze Story-Einleitung für eine Mission basierend auf: $currentBriefingText",
                            systemPrompt: systemPrompt,
                            aiLanguage: _selectedAiLanguage,
                          );

                          if (!mounted) return;

                          if (generatedText != null && generatedText.isNotEmpty) {
                            _briefingTextController.text = generatedText;
                            await huntProvider.updateHuntSettings(
                              hunt.name,
                              _displayNameController.text,
                              _briefingTextController.text,
                              _briefingImagePathNotifier.value,
                              int.tryParse(_targetTimeController.text) ?? 0,
                              hunt.allowRiddleSkips,
                              hunt.showDashboard,
                              _selectedArchetype,
                              _selectedAgeGroup,
                              _aiSystemPromptController.text,
                              _selectedModifiersController.text
                                  .split(',')
                                  .map((e) => e.trim())
                                  .where((e) => e.isNotEmpty)
                                  .toList(),
                              _selectedAiLanguage,
                              _selectedThemeId,
                              _hintsEnabledNotifier.value,
                              int.tryParse(_hintDelayInSecondsController.text) ?? 90,
                              _hintDeductsPointsNotifier.value,
                              int.tryParse(_hintPointDeductionController.text) ?? 5,
                              _briefingAudioPathNotifier.value,
                              _briefingAudioLoopNotifier.value,
                              _briefingAudioVolumeNotifier.value,
                            );
                          }
                        } catch (e) {
                          if (!innerContext.mounted) return;
                          messenger.showSnackBar(SnackBar(
                            content: Text('Fehler bei KI-Generierung: ${e.toString()}'),
                            backgroundColor: Colors.red,
                          ));
                        } finally {
                          if (innerContext.mounted) {
                            messenger.hideCurrentSnackBar();
                          }
                        }
                      },
                      variant: AppButtonVariant.tertiary,
                      tooltip: 'KI-Text generieren',
                      child: const Icon(Icons.auto_awesome),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            ValueListenableBuilder<String?>(
              valueListenable: _briefingImagePathNotifier,
              builder: (context, briefingImagePath, child) {
                return Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade700),
                    borderRadius: BorderRadius.circular(8),
                    image: briefingImagePath != null
                    ? DecorationImage(
                        image: FileImage(File(uriToCorrectFilePath(briefingImagePath))),
                        fit: BoxFit.cover,
                      )
                    : null,
                  ),
                  child: briefingImagePath == null
                      ? const Center(child: Text('Kein Briefing-Bild'))
                      : null,
                );
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                AppButton(
                  size: AppButtonSize.small,
                  onPressed: () => _handleImageSelection(_pickImageFromCamera),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.camera_alt_outlined),
                      SizedBox(width: 8),
                      Text('Kamera'),
                    ],
                  ),
                ),
                AppButton(
                  size: AppButtonSize.small,
                  onPressed: () => _handleImageSelection(_pickImageFromGallery),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.photo_library_outlined),
                      SizedBox(width: 8),
                      Text('Galerie'),
                    ],
                  ),
                ),
                AppButton(
                  size: AppButtonSize.small,
                  onPressed: () => _handleImageSelection(_generateAiImage),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_outlined),
                      SizedBox(width: 8),
                      Text('KI-Bild'),
                    ],
                  ),
                ),
                ValueListenableBuilder<String?>(
                  valueListenable: _briefingImagePathNotifier,
                  builder: (context, briefingImagePath, child) {
                    if (briefingImagePath == null) {
                      return const SizedBox.shrink();
                    }
                    return AppButton(
                      size: AppButtonSize.small,
                      onPressed: () {
                        _briefingImagePathNotifier.value = null;
                      },
                      variant: AppButtonVariant.tertiary,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline),
                          SizedBox(width: 8),
                          Text('Entfernen'),
                        ],
                      ),
                    );
                  },
                )
              ],
            ),
            const SizedBox(height: 32),
            Text('Missions-Audio', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ValueListenableBuilder<String?>(
              valueListenable: _briefingAudioPathNotifier,
              builder: (context, briefingAudioPath, child) {
                if (briefingAudioPath == null) {
                  return const Center(child: Text('Kein Briefing-Audio ausgewählt.'));
                }
                return AudioPlayerWidget(
                  path: briefingAudioPath,
                  autostart: false,
                  mediaOptions: MediaOptions(
                    loop: _briefingAudioLoopNotifier.value,
                    volume: _briefingAudioVolumeNotifier.value,
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                AppButton(
                  onPressed: () async {
                    final newPath = await _mediaService.pickMedia(ImageSource.gallery, 'audio', huntName: hunt.name);
                    if (newPath != null) {
                      _briefingAudioPathNotifier.value = newPath;
                    }
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.audiotrack_outlined),
                      SizedBox(width: 8),
                      Text('Audio auswählen'),
                    ],
                  ),
                ),
                ValueListenableBuilder<String?>(
                  valueListenable: _briefingAudioPathNotifier,
                  builder: (context, briefingAudioPath, child) {
                    if (briefingAudioPath == null) {
                      return const SizedBox.shrink();
                    }
                    return AppButton(
                      onPressed: () {
                        _briefingAudioPathNotifier.value = null;
                      },
                      variant: AppButtonVariant.tertiary,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline),
                          SizedBox(width: 8),
                          Text('Audio entfernen'),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            ValueListenableBuilder<bool>(
              valueListenable: _briefingAudioLoopNotifier,
              builder: (context, loop, child) {
                return SwitchListTile(
                  title: const Text('Audio loopen'),
                  value: loop,
                  onChanged: (value) {
                    _briefingAudioLoopNotifier.value = value;
                  },
                );
              },
            ),
            ValueListenableBuilder<double>(
              valueListenable: _briefingAudioVolumeNotifier,
              builder: (context, volume, child) {
                return ListTile(
                  title: const Text('Lautstärke'),
                  subtitle: Slider(
                    value: volume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    label: (volume * 100).toInt().toString(),
                    onChanged: (value) {
                      _briefingAudioVolumeNotifier.value = value;
                    },
                  ),
                  trailing: Text('${(volume * 100).toInt()}%'),
                );
              },
            ),
            const SizedBox(height: 32),
            TextFormField(
              controller: _targetTimeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Missionszeit (Minuten)',
                hintText: 'z.B. 60',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return null;
                }
                if (int.tryParse(value) == null) {
                  return 'Bitte eine gültige Zahl eingeben.';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            Text('KI-Einstellungen', style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedArchetype,
              decoration: const InputDecoration(labelText: 'Archetyp'),
              items: AiPromptLibrary.archetypePrompts.keys.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedArchetype = newValue;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedAgeGroup,
              decoration: const InputDecoration(labelText: 'Altersgruppe'),
              items: AiPromptLibrary.ageGroupPrompts.keys.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedAgeGroup = newValue;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _selectedModifiersController,
              decoration: const InputDecoration(
                labelText: 'Modifikatoren (Komma-getrennt)',
                hintText: 'z.B. lustig, gruselig, schnell',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _aiSystemPromptController,
              decoration: const InputDecoration(
                labelText: 'KI System Prompt (optional)',
                hintText: 'Zusätzliche Anweisungen für die KI',
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedAiLanguage,
              decoration: const InputDecoration(labelText: 'KI Sprache'),
              items: _languageOptions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedAiLanguage = newValue;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedThemeId,
              decoration: const InputDecoration(labelText: 'Theme'),
              items: Themes.allThemeIds.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedThemeId = newValue;
                });
              },
            ),
            if (_selectedThemeId != null) _buildThemePreviewCard(),
            const SizedBox(height: 32),
            Text('Hinweissystem', style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 16),
            ValueListenableBuilder<bool>(
              valueListenable: _hintsEnabledNotifier,
              builder: (context, hintsEnabled, child) {
                return SwitchListTile(
                  title: const Text('Hinweise aktivieren'),
                  value: hintsEnabled,
                  onChanged: (value) {
                    _hintsEnabledNotifier.value = value;
                  },
                );
              },
            ),
            if (_hintsEnabledNotifier.value) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _hintDelayInSecondsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Verzögerung für Hinweise (Sekunden)',
                  hintText: 'z.B. 90',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Bitte eine Zahl eingeben.';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Bitte eine gültige Zahl eingeben.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<bool>(
                valueListenable: _hintDeductsPointsNotifier,
                builder: (context, hintDeductsPoints, child) {
                  return SwitchListTile(
                    title: const Text('Punktabzug für Hinweise'),
                    value: hintDeductsPoints,
                    onChanged: (value) {
                      _hintDeductsPointsNotifier.value = value;
                    },
                  );
                },
              ),
              if (_hintDeductsPointsNotifier.value) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _hintPointDeductionController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Höhe des Punktabzugs (%)',
                    hintText: 'z.B. 5',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Bitte eine Zahl eingeben.';
                    }
                    final int? parsedValue = int.tryParse(value);
                    if (parsedValue == null || parsedValue < 0 || parsedValue > 100) {
                      return 'Bitte eine Zahl zwischen 0 und 100 eingeben.';
                    }
                    return null;
                  },
                ),
              ],
            ],
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Dashboard in der Übersicht anzeigen'),
              value: hunt.showDashboard,
              onChanged: (bool value) {
                huntProvider.updateShowDashboard(value);
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Rätsel überspringen erlauben'),
              subtitle: const Text('Spieler können Rätsel gegen Punktabzug überspringen'),
              value: hunt.allowRiddleSkips,
              onChanged: (bool value) {
                huntProvider.updateAllowRiddleSkips(value);
              },
            ),
            const SizedBox(height: 32),
            AppButton(
              onPressed: () async {
                await _saveHunt(huntProvider);
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.save),
                  SizedBox(width: 8),
                  Text('Mission speichern'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
