// lib/features/admin/widgets/ai_image_generator_dialog.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/services/ai_service.dart';



class AiImageGeneratorDialog extends StatefulWidget {
  final AiService aiService;
  final String? systemPrompt;
  const AiImageGeneratorDialog({super.key, required this.aiService, this.systemPrompt});

  @override
  State<AiImageGeneratorDialog> createState() => _AiImageGeneratorDialogState();
}

class _AiImageGeneratorDialogState extends State<AiImageGeneratorDialog> {
  final _promptController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  File? _generatedImageFile;
  bool _showAdvancedOptions = false;
  String? _selectedPerspective;
  String? _selectedLighting;
  String? _selectedMood;
  String? _selectedStyle; // New variable for style

  @override
  void initState() {
    super.initState();
    _promptController.text = ''; // Clear prompt on init
  }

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
    if (_selectedStyle != null) {
      fullPrompt += ', Stil: $_selectedStyle';
    }

    try {
      final file = await widget.aiService.generateAndSaveImage(
        fullPrompt,
        systemPrompt: widget.systemPrompt,
      );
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

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KI-Bild erstellen'),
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
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top side: Image Preview
            Expanded(
              flex: 3, // Takes 3/5 of the space
              child: Center(
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : _generatedImageFile != null
                        ? Image.file(_generatedImageFile!, fit: BoxFit.contain)
                        : Container(
                            color: Colors.black.withOpacity(0.2),
                            child: const Center(child: Icon(Icons.image_outlined, size: 80, color: Colors.white24)),
                          ),
              ),
            ),
            // Bottom side: Controls
            Expanded(
              flex: 2, // Takes 2/5 of the space
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_errorMessage != null) ...[
                      Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent)),
                      const SizedBox(height: 16),
                    ],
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
                      // Dropdown for Perspective
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Perspektive',
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedPerspective,
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Keine')),
                          DropdownMenuItem(value: 'Detailansicht', child: Text('Detailansicht')),
                          DropdownMenuItem(value: 'Weitwinkel', child: Text('Weitwinkel')),
                          DropdownMenuItem(value: 'Vogelperspektive', child: Text('Vogelperspektive')),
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
                          DropdownMenuItem(value: null, child: Text('Keine')),
                          DropdownMenuItem(value: 'Tag', child: Text('Tag')),
                          DropdownMenuItem(value: 'Nacht', child: Text('Nacht')),
                          DropdownMenuItem(value: 'Dämmerung', child: Text('Dämmerung')),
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
                          DropdownMenuItem(value: null, child: Text('Keine')),
                          DropdownMenuItem(value: 'Rätselhaft', child: Text('Rätselhaft')),
                          DropdownMenuItem(value: 'Unheimlich', child: Text('Unheimlich')),
                          DropdownMenuItem(value: 'Neutral', child: Text('Neutral')),
                          DropdownMenuItem(value: 'Melancholisch', child: Text('Melancholisch')),
                          DropdownMenuItem(value: 'Fröhlich', child: Text('Fröhlich')),
                          DropdownMenuItem(value: 'Friedlich', child: Text('Friedlich')),
                          DropdownMenuItem(value: 'Dramatisch', child: Text('Dramatisch')),
                          DropdownMenuItem(value: 'Mysteriös', child: Text('Mysteriös')),
                        ],
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedMood = newValue;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      // Dropdown for Style
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Stil',
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedStyle,
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Kein')),
                          DropdownMenuItem(value: 'Foto', child: Text('Foto')),
                          DropdownMenuItem(value: 'Zeichnung', child: Text('Zeichnung')),
                          DropdownMenuItem(value: 'Comic', child: Text('Comic')),
                          DropdownMenuItem(value: 'Modern', child: Text('Modern')),
                          DropdownMenuItem(value: 'Futuristisch', child: Text('Futuristisch')),
                          DropdownMenuItem(value: 'Historisch', child: Text('Historisch')),
                        ],
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedStyle = newValue;
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}