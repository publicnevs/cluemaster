// lib/features/admin/widgets/ai_image_generator_dialog.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/services/clue_service.dart';

/// Ein Dialogfenster zur Erzeugung von Bildern mittels einer KI.
///
/// Dieses StatefulWidget kapselt die gesamte Logik:
/// - Eingabe eines Prompts (Textbeschreibung).
/// - Auswahl eines vordefinierten Stils.
/// - Anzeige eines Ladezustands während der API-Anfrage.
/// - Darstellung des generierten Bildes oder einer Fehlermeldung.
/// - Rückgabe des Dateipfads des erfolgreich gespeicherten Bildes.
class AiImageGeneratorDialog extends StatefulWidget {
  final ClueService clueService;
  // NEU: Nimmt einen optionalen Start-Prompt entgegen
  final String? initialPrompt;

  const AiImageGeneratorDialog({
    super.key, 
    required this.clueService,
    this.initialPrompt, // NEU
  });

  @override
  State<AiImageGeneratorDialog> createState() => _AiImageGeneratorDialogState();
}

class _AiImageGeneratorDialogState extends State<AiImageGeneratorDialog> {
  final _promptController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  File? _generatedImageFile;
  String _selectedStyle = 'Foto'; // Standard-Stil

  @override
  void initState() {
    super.initState();
    // NEU: Füllt das Textfeld mit dem übergebenen Prompt vor
    if (widget.initialPrompt != null) {
      _promptController.text = widget.initialPrompt!;
    }
  }

  /// Startet den Prozess der Bildgenerierung.
  Future<void> _generateImage() async {
    if (_promptController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Bitte beschreibe das gewünschte Bild.');
      return;
    }
    // UI in den Ladezustand versetzen
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _generatedImageFile = null;
    });

    // Kombiniert den User-Prompt mit dem ausgewählten Stil
    final fullPrompt = '${_promptController.text.trim()}, im Stil: $_selectedStyle';

    try {
      final file = await widget.clueService.generateAndSaveImage(fullPrompt);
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
            // Zeigt eine Fehlermeldung an, falls vorhanden
            if (_errorMessage != null) ...[
              Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent)),
              const SizedBox(height: 16),
            ],
            // Der Container für das Bild oder die Ladeanzeige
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
            // Eingabefeld für die Bildbeschreibung
            TextField(
              controller: _promptController,
              decoration: const InputDecoration(
                labelText: 'Bildbeschreibung (Prompt)',
                hintText: 'z.B. Eine alte Schatzkarte auf einem Holztisch',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            // Auswahl der Stilvorlagen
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
          // Der Button ändert seine Funktion: erst generieren, dann verwenden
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