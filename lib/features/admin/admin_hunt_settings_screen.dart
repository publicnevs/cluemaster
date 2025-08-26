// lib/features/admin/admin_hunt_settings_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/services/ai_service.dart';
import '../../core/services/ai_prompt_library.dart'; // Added this line
import 'state/hunt_provider.dart';
import 'services/editor_media_service.dart';
import 'widgets/ai_image_generator_dialog.dart';

class AdminHuntSettingsScreen extends StatefulWidget {
  const AdminHuntSettingsScreen({super.key});

  @override
  State<AdminHuntSettingsScreen> createState() => _AdminHuntSettingsScreenState();
}

class _AdminHuntSettingsScreenState extends State<AdminHuntSettingsScreen> {
  late TextEditingController _aiSystemPromptController;
  late TextEditingController _selectedModifiersController;
  String? _selectedArchetype;
  String? _selectedAgeGroup;
  String? _selectedAiLanguage;

  static const List<String> _archetypeOptions = [
    'Abenteuerlich',
    'Detektiv',
    'Fantasy',
    'Science-Fiction',
    'Historisch',
    'Horror',
    'Humorvoll',
  ];

  static const List<String> _ageGroupOptions = [
    'Alle',
    'Kinder (6-12)',
    'Jugendliche (13-17)',
    'Erwachsene (18+)',
  ];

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
    _aiSystemPromptController = TextEditingController(text: hunt.aiSystemPrompt ?? '');
    _selectedModifiersController = TextEditingController(text: hunt.selectedModifiers?.join(', ') ?? '');
    _selectedArchetype = hunt.archetype;
    _selectedAgeGroup = hunt.ageGroup;
    _selectedAiLanguage = hunt.aiLanguage;
  }

  @override
  void dispose() {
    _aiSystemPromptController.dispose();
    _selectedModifiersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final huntProvider = Provider.of<HuntProvider>(context);
    final hunt = huntProvider.hunt;

    final nameController = TextEditingController(text: hunt.name);
    final briefingTextController =
        TextEditingController(text: hunt.briefingText ?? '');
    final targetTimeController = TextEditingController(text: hunt.targetTimeInMinutes?.toString() ?? '');
    // We need a way to manage the state of the briefing image path within the widget,
    // as it can be changed by the user before saving.
    // Using a ValueNotifier is a simple way to do this without a full StatefulWidget.
    final briefingImagePathNotifier =
        ValueNotifier<String?>(hunt.briefingImageUrl);

    final formKey = GlobalKey<FormState>();
    final mediaService = EditorMediaService();
    final aiService = AiService();

    Future<void> handleImageSelection(
        Future<String?> Function() getImage) async {
      final newPath = await getImage();
      if (newPath != null) {
        briefingImagePathNotifier.value = newPath;
      }
    }

    Future<String?> pickImageFromCamera() async {
      return await mediaService.pickMedia(ImageSource.camera, 'image');
    }

    Future<String?> pickImageFromGallery() async {
      return await mediaService.pickMedia(ImageSource.gallery, 'image');
    }

    Future<String?> generateAiImage() async {
      final imagePath = await showDialog<String>(
        context: context,
        builder: (_) => AiImageGeneratorDialog(aiService: aiService),
      );
      if (imagePath != null) {
        return 'file://$imagePath';
      }
      return null;
    }

    Future<void> saveHunt() async {
      if (formKey.currentState!.validate()) {
        await huntProvider.updateHuntSettings(
          nameController.text,
          briefingTextController.text,
          briefingImagePathNotifier.value,
          int.tryParse(targetTimeController.text) ?? 0, // Parse to int, default to 0 if invalid
          hunt.allowRiddleSkips,
          hunt.showDashboard,
          _selectedArchetype, // Pass new archetype
          _selectedAgeGroup, // Pass new age group
          _aiSystemPromptController.text, // Pass new AI system prompt
          _selectedModifiersController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(), // Parse and pass new modifiers
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Mission "${nameController.text}" gespeichert.'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    }

    return Scaffold(
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Name der Mission',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Name der Mission *',
                hintText: 'z.B. Schatzsuche im Park',
              ),
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) {
                  return 'Der Name darf nicht leer sein.';
                }
                // This validation needs to be updated to get existing hunt names from a different source
                return null;
              },
            ),
            const Divider(height: 40),
            Text('Missions-Briefing',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row( // Wrap in Row to add AI button
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: briefingTextController,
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
                // AI Button
                Builder( // Use Builder to get a new context for ScaffoldMessenger
                  builder: (innerContext) {
                    return IconButton(
                      icon: const Icon(Icons.auto_awesome),
                      tooltip: 'KI-Text generieren',
                      onPressed: () async {
                        // Show loading indicator
                        ScaffoldMessenger.of(innerContext).showSnackBar(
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
                          final currentBriefingText = briefingTextController.text;
                          final effectiveArchetype = hunt.archetype ?? AiPromptLibrary.defaultArchetype;
                          final effectiveAgeGroup = hunt.ageGroup ?? AiPromptLibrary.defaultAgeGroup;
                          final effectiveModifiers = hunt.selectedModifiers ?? [];

                          final systemPrompt = AiPromptLibrary.generateBriefingSystemPrompt( // Use new method
                            archetype: effectiveArchetype,
                            ageGroup: effectiveAgeGroup,
                            selectedModifiers: effectiveModifiers,
                          );

                          final generatedText = await aiService.generateMissionWithAi(
                            currentBriefingText.isEmpty ? "Generiere eine kurze Story-Einleitung für eine Mission." : "Generiere eine kurze Story-Einleitung für eine Mission basierend auf: $currentBriefingText", // Refined user prompt
                            systemPrompt: systemPrompt,
                            aiLanguage: _selectedAiLanguage, // Pass AI language
                          );

                          if (generatedText != null && generatedText.isNotEmpty) {
                            briefingTextController.text = generatedText;
                            // Save changes after AI generation
                            await huntProvider.updateHuntSettings(
                              nameController.text,
                              briefingTextController.text,
                              briefingImagePathNotifier.value,
                              int.tryParse(targetTimeController.text) ?? 0,
                              hunt.allowRiddleSkips,
                              hunt.showDashboard,
                              _selectedArchetype, // Pass existing archetype
                              _selectedAgeGroup, // Pass existing ageGroup
                              _aiSystemPromptController.text, // Pass existing aiSystemPrompt
                              _selectedModifiersController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(), // Parse and pass new modifiers
                              _selectedAiLanguage, // Pass existing aiLanguage
                            );
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(innerContext).showSnackBar(
                            SnackBar(
                              content: Text('Fehler bei KI-Generierung: ${e.toString()}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        } finally {
                          ScaffoldMessenger.of(innerContext).hideCurrentSnackBar(); // Hide loading indicator
                        }
                      },
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            ValueListenableBuilder<String?>(
              valueListenable: briefingImagePathNotifier,
              builder: (context, briefingImagePath, child) {
                return Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade700),
                    borderRadius: BorderRadius.circular(8),
                    image: briefingImagePath != null
                        ? DecorationImage(
                            image: FileImage(File(
                                briefingImagePath.replaceFirst('file://', ''))),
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
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(horizontal: 8)), // Reduced padding
                  onPressed: () => handleImageSelection(pickImageFromCamera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamera', style: TextStyle(fontSize: 12)),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(horizontal: 8)), // Reduced padding
                  onPressed: () => handleImageSelection(pickImageFromGallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galerie', style: TextStyle(fontSize: 12)),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(horizontal: 8)), // Reduced padding
                  onPressed: () => handleImageSelection(generateAiImage),
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: const Text('KI-Bild', style: TextStyle(fontSize: 12)),
                ),
                ValueListenableBuilder<String?>(
                  valueListenable: briefingImagePathNotifier,
                  builder: (context, briefingImagePath, child) {
                    if (briefingImagePath == null) {
                      return const SizedBox.shrink();
                    }
                    return TextButton.icon(
                      onPressed: () {
                        briefingImagePathNotifier.value = null;
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Entfernen'),
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.redAccent),
                    );
                  },
                )
              ],
            ),
            const SizedBox(height: 32),
            const SizedBox(height: 32),
            TextFormField(
              controller: targetTimeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Missionszeit (Minuten)',
                hintText: 'z.B. 60',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return null; // Not mandatory, so no error if empty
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
              value: _selectedArchetype,
              decoration: const InputDecoration(labelText: 'Archetyp'),
              items: _archetypeOptions.map((String value) {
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
              value: _selectedAgeGroup,
              decoration: const InputDecoration(labelText: 'Altersgruppe'),
              items: _ageGroupOptions.map((String value) {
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
              value: _selectedAiLanguage,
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
            SwitchListTile(
              title: const Text('Dashboard in der Übersicht anzeigen'),
              value: hunt.showDashboard,
              onChanged: (bool value) {
                huntProvider.updateShowDashboard(
                  value,
                  hunt.archetype, // Pass existing archetype
                  hunt.ageGroup, // Pass existing ageGroup
                  hunt.aiSystemPrompt, // Pass existing aiSystemPrompt
                  hunt.selectedModifiers, // Pass existing selectedModifiers
                  hunt.aiLanguage, // Pass existing aiLanguage
                );
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async { // Made onPressed async
                await saveHunt(); // Await saveHunt
              },
              icon: const Icon(Icons.save),
              label: const Text('Mission speichern'),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  textStyle: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}