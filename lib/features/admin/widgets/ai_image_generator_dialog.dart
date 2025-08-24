// lib/features/admin/widgets/ai_image_generator_dialog.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/services/ai_service.dart';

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
  String _selectedStyle = 'Foto';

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

    final fullPrompt = '${_promptController.text.trim()}, im Stil: $_selectedStyle';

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
            Wrap(
              spacing: 8.0,
              children: ['Foto', 'Zeichnung', 'Fantasy'].map((style) {
                return ChoiceChip(
                  label: Text(style),
                  selected: _selectedStyle == style,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedStyle = style);
                  },
                );
              }).toList(),
            )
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