// lib/features/admin/widgets/ai_image_generator_dialog.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/services/ai_service.dart';

// 1. Definition der neuen Klasse
class PromptTemplate {
  final String name; // Name des Templates (z.B. "Antikes Artefakt")
  final String category; // Kategorie (z.B. "Objekte")
  final String promptText; // Der eigentliche Prompt-Text mit Platzhaltern
  
  // Optionale Voreinstellungen für den geführten Modus
  final String? perspective;
  final String? lighting;
  final String? mood;

  PromptTemplate({
    required this.name,
    required this.category,
    required this.promptText,
    this.perspective,
    this.lighting,
    this.mood,
  });
}

class AiImageGeneratorDialog extends StatefulWidget {
  final AiService aiService;
  const AiImageGeneratorDialog({super.key, required this.aiService});

  @override
  State<AiImageGeneratorDialog> createState() => _AiImageGeneratorDialogState();
}

class _AiImageGeneratorDialogState extends State<AiImageGeneratorDialog> {
  final _promptController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  File? _generatedImageFile;
  PromptTemplate? _selectedTemplate = _templates.first;
  bool _showAdvancedOptions = false;
  String? _selectedPerspective;
  String? _selectedLighting;
  String? _selectedMood;

  @override
  void initState() {
    super.initState();
    _promptController.text = _selectedTemplate!.promptText;
  }

  // 2. Neue Datenstruktur im State
  static final List<PromptTemplate> _templates = [
    // Kategorie: Objekte & Gegenstände
    PromptTemplate(
      name: 'Antikes Artefakt',
      category: 'Objekte',
      promptText: 'Fotorealistisches Bild von: \$SUBJECT, ein altes, mysteriöses Artefakt, das auf einem Samtkissen ruht.',
      lighting: 'Dämmerung',
      mood: 'Rätselhaft',
    ),
    PromptTemplate(
      name: 'Verlorener Gegenstand',
      category: 'Objekte',
      promptText: 'Ein einzelner, vergessener Gegenstand, \$SUBJECT, liegt in \$LOCATION.',
      mood: 'Neutral',
    ),

    // Kategorie: Karten & Dokumente
    PromptTemplate(
      name: 'Geheime Blaupause',
      category: 'Dokumente',
      promptText: 'Eine technische Blaupause auf altem Papier, die den Aufbau von \$SUBJECT zeigt, mit handschriftlichen Notizen.',
      perspective: 'Detailansicht',
    ),
    PromptTemplate(
      name: 'Kryptische Nachricht',
      category: 'Dokumente',
      promptText: 'Eine Nahaufnahme von einer kryptischen Nachricht, die in \$SURFACE eingraviert ist. Die Symbole zeigen \$DETAIL.',
    ),
    PromptTemplate(
      name: 'Alte Fotografie',
      category: 'Dokumente',
      promptText: 'Ein altes, vergilbtes Schwarz-Weiß-Foto, das \$SUBJECT in der Vergangenheit zeigt, Sepia-Töne, mit Rissen und Gebrauchsspuren.',
    ),

    // Kategorie: Orte & Szenen
    PromptTemplate(
      name: 'Versteckter Eingang',
      category: 'Orte',
      promptText: 'Ein versteckter Eingang zu \$LOCATION, getarnt durch \$DETAIL, mysteriöse, schattige Atmosphäre.',
      lighting: 'Nacht',
      mood: 'Mysteriös',
    ),
    PromptTemplate(
      name: 'Rätselhafter Ort',
      category: 'Orte',
      promptText: 'Ein unheimlicher, verlassener Ort, \$LOCATION, in der Mitte liegt ein Hinweis: \$SUBJECT. Die Szene ist in dichten Nebel gehüllt, Nachtaufnahme.',
      lighting: 'Nacht',
      mood: 'Unheimlich',
    ),
  ];

  Future<void> _generateImage() async {
    if (_promptController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Bitte beschreibe das gewünschte Bild.');
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _generatedImageFile = null;
    });

    String fullPrompt = _promptController.text.trim();
    if (_selectedPerspective != null) {
      fullPrompt += ', Perspektive: $_selectedPerspective';
    }
    if (_selectedLighting != null) {
      fullPrompt += ', Beleuchtung: $_selectedLighting';
    }
    if (_selectedMood != null) {
      fullPrompt += ', Stimmung: $_selectedMood';
    }

    try {
      final file = await widget.aiService.generateAndSaveImage(fullPrompt);
      if (mounted) {
        setState(() {
          _generatedImageFile = file;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Fehler: ${e.toString()}";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _setCursorToFirstPlaceholder(String text) {
    final regex = RegExp(r'\$[A-Z]+'); // Matches \$SUBJECT, \$LOCATION etc.
    final match = regex.firstMatch(text);
    if (match != null) {
      _promptController.value = _promptController.value.copyWith(
        selection: TextSelection.fromPosition(
          TextPosition(offset: match.start),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('KI-Bild erstellen'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_errorMessage != null) ...[
              Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent)),
              const SizedBox(height: 16),
            ],
            SizedBox(
              height: 250,
              width: 250,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _generatedImageFile != null
                      ? Image.file(_generatedImageFile!, fit: BoxFit.contain)
                      : Container(
                          color: Colors.black.withOpacity(0.2),
                          child: const Center(child: Icon(Icons.image_outlined, size: 80, color: Colors.white24)),
                        ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _promptController,
              decoration: const InputDecoration(
                labelText: 'Bildbeschreibung (Prompt)',
                hintText: 'z.B. Eine alte Schatzkarte auf einem Holztisch',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            // Dropdown for Categories
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Kategorie',
                border: OutlineInputBorder(),
              ),
              value: _selectedTemplate?.category, // Initial value
              items: _templates.map((template) => template.category).toSet().map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (String? newCategory) {
                if (newCategory != null) {
                  setState(() {
                    // Select the first template of the new category by default
                    _selectedTemplate = _templates.firstWhere((template) => template.category == newCategory);
                    _promptController.text = _selectedTemplate!.promptText;
                    _selectedPerspective = _selectedTemplate!.perspective;
                    _selectedLighting = _selectedTemplate!.lighting;
                    _selectedMood = _selectedTemplate!.mood;
                    _setCursorToFirstPlaceholder(_promptController.text);
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            // Dropdown for Templates within selected Category
            // Dropdown for Templates within selected Category
            TextField(
              controller: _promptController,
              decoration: const InputDecoration(
                labelText: 'Bildbeschreibung (Prompt)',
                hintText: 'z.B. Eine alte Schatzkarte auf einem Holztisch',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: Icon(_showAdvancedOptions ? Icons.visibility_off : Icons.visibility),
              label: Text(_showAdvancedOptions ? 'Erweiterte Optionen ausblenden' : 'Erweiterte Optionen anzeigen'),
              onPressed: () {
                setState(() {
                  _showAdvancedOptions = !_showAdvancedOptions;
                });
              },
            ),
            if (_showAdvancedOptions) ...[
              const SizedBox(height: 16),
              // Dropdown for Categories
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Kategorie',
                  border: OutlineInputBorder(),
                ),
                value: _selectedTemplate?.category, // Initial value
                items: _templates.map((template) => template.category).toSet().map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newCategory) {
                  if (newCategory != null) {
                    setState(() {
                      // Select the first template of the new category by default
                      _selectedTemplate = _templates.firstWhere((template) => template.category == newCategory);
                      _promptController.text = _selectedTemplate!.promptText;
                      _selectedPerspective = _selectedTemplate!.perspective;
                      _selectedLighting = _selectedTemplate!.lighting;
                      _selectedMood = _selectedTemplate!.mood;
                      _setCursorToFirstPlaceholder(_promptController.text);
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              // Dropdown for Templates within selected Category
              DropdownButtonFormField<PromptTemplate>(
                decoration: const InputDecoration(
                  labelText: 'Vorlage',
                  border: OutlineInputBorder(),
                ),
                value: _selectedTemplate, // Initial value
                items: _templates
                    .where((template) => template.category == _selectedTemplate?.category)
                    .map((template) {
                  // The error was on the next line
                  return DropdownMenuItem<PromptTemplate>(
                    value: template,
                    child: Text(template.name),
                  );
                }).toList(),
                onChanged: (PromptTemplate? newTemplate) {
                  if (newTemplate != null) {
                    setState(() {
                      _selectedTemplate = newTemplate;
                      _promptController.text = _selectedTemplate!.promptText;
                      _selectedPerspective = _selectedTemplate!.perspective;
                      _selectedLighting = _selectedTemplate!.lighting;
                      _selectedMood = _selectedTemplate!.mood;
                      _setCursorToFirstPlaceholder(_promptController.text);
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              // Dropdown for Perspective
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Perspektive',
                  border: OutlineInputBorder(),
                ),
                value: _selectedPerspective,
                items: const [
                  DropdownMenuItem(value: null, child: const Text('Keine')),
                  DropdownMenuItem(value: 'Detailansicht', child: const Text('Detailansicht')),
                  DropdownMenuItem(value: 'Weitwinkel', child: const Text('Weitwinkel')),
                  DropdownMenuItem(value: 'Vogelperspektive', child: const Text('Vogelperspektive')),
                ],
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedPerspective = newValue;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Dropdown for Lighting
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Beleuchtung',
                  border: OutlineInputBorder(),
                ),
                value: _selectedLighting,
                items: const [
                  DropdownMenuItem(value: null, child: const Text('Keine')),
                  DropdownMenuItem(value: 'Tag', child: const Text('Tag')),
                  DropdownMenuItem(value: 'Nacht', child: const Text('Nacht')),
                  DropdownMenuItem(value: 'Dämmerung', child: const Text('Dämmerung')),
                ],
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedLighting = newValue;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Dropdown for Mood
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Stimmung',
                  border: OutlineInputBorder(),
                ),
                value: _selectedMood,
                items: const [
                  DropdownMenuItem(value: null, child: const Text('Keine')),
                  DropdownMenuItem(value: 'Rätselhaft', child: const Text('Rätselhaft')),
                  DropdownMenuItem(value: 'Unheimlich', child: const Text('Unheimlich')),
                  DropdownMenuItem(value: 'Neutral', child: const Text('Neutral')),
                  DropdownMenuItem(value: 'Melancholisch', child: const Text('Melancholisch')),
                ],
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedMood = newValue;
                  });
                },
              ),
            ],
            const SizedBox(height: 16),
            // Dropdown for Perspective
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Perspektive',
                border: OutlineInputBorder(),
              ),
              value: _selectedPerspective,
              items: const [
                DropdownMenuItem(value: null, child: const Text('Keine')),
                DropdownMenuItem(value: 'Detailansicht', child: const Text('Detailansicht')),
                DropdownMenuItem(value: 'Weitwinkel', child: const Text('Weitwinkel')),
                DropdownMenuItem(value: 'Vogelperspektive', child: const Text('Vogelperspektive')),
              ],
              onChanged: (String? newValue) {
                setState(() {
                  _selectedPerspective = newValue;
                });
              },
            ),
            const SizedBox(height: 16),
            // Dropdown for Lighting
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Beleuchtung',
                border: OutlineInputBorder(),
              ),
              value: _selectedLighting,
              items: const [
                DropdownMenuItem(value: null, child: const Text('Keine')),
                DropdownMenuItem(value: 'Tag', child: const Text('Tag')),
                DropdownMenuItem(value: 'Nacht', child: const Text('Nacht')),
                DropdownMenuItem(value: 'Dämmerung', child: const Text('Dämmerung')),
              ],
              onChanged: (String? newValue) {
                setState(() {
                  _selectedLighting = newValue;
                });
              },
            ),
            const SizedBox(height: 16),
            // Dropdown for Mood
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Stimmung',
                border: OutlineInputBorder(),
              ),
              value: _selectedMood,
              items: const [
                DropdownMenuItem(value: null, child: const Text('Keine')),
                DropdownMenuItem(value: 'Rätselhaft', child: const Text('Rätselhaft')),
                DropdownMenuItem(value: 'Unheimlich', child: const Text('Unheimlich')),
                DropdownMenuItem(value: 'Neutral', child: const Text('Neutral')),
                DropdownMenuItem(value: 'Melancholisch', child: const Text('Melancholisch')),
              ],
              onChanged: (String? newValue) {
                setState(() {
                  _selectedMood = newValue;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
        ElevatedButton(
          onPressed: _isLoading 
              ? null 
              : (_generatedImageFile != null 
                  ? () => Navigator.pop(context, _generatedImageFile!.path) 
                  : _generateImage),
          child: Text(_generatedImageFile != null ? 'Bild verwenden' : 'Generieren'),
        ),
      ],
    );
  }
}