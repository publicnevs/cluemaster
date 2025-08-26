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

class AdminHuntSettingsScreen extends StatelessWidget {
  const AdminHuntSettingsScreen({super.key});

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
            const SizedBox(height: 16),
            // Display Archetype, Age Group, Modifiers
            Text('Archetyp: ${hunt.archetype ?? 'Nicht ausgewählt'}', style: Theme.of(context).textTheme.bodyMedium),
            Text('Altersgruppe: ${hunt.ageGroup ?? 'Nicht ausgewählt'}', style: Theme.of(context).textTheme.bodyMedium),
            if (hunt.selectedModifiers != null && hunt.selectedModifiers!.isNotEmpty)
              Text('Modifikatoren: ${hunt.selectedModifiers!.join(', ')}', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Dashboard in der Übersicht anzeigen'),
              value: hunt.showDashboard,
              onChanged: (bool value) {
                huntProvider.updateShowDashboard(value);
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: saveHunt,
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