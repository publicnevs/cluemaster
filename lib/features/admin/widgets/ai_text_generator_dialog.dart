// lib/features/admin/widgets/ai_text_generator_dialog.dart

import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/services/ai_service.dart';

class AiTextGeneratorDialog extends StatefulWidget {
  final AiService aiService;
  final String systemPrompt;
  final String initialText;
  final String dialogTitle;
  final String generationPrompt;
  final String? aiLanguage;

  const AiTextGeneratorDialog({
    super.key,
    required this.aiService,
    required this.systemPrompt,
    required this.initialText,
    this.dialogTitle = 'KI-Text generieren',
    this.generationPrompt = 'Generiere einen kurzen, prägnanten beschreibenden Text basierend auf den folgenden Stichworten:',
    this.aiLanguage,
  });

  @override
  State<AiTextGeneratorDialog> createState() => _AiTextGeneratorDialogState();
}

class _AiTextGeneratorDialogState extends State<AiTextGeneratorDialog> {
  late TextEditingController _keywordController;
  String _originalText = '';
  String _previewText = '';
  bool _isLoading = false;
  final List<String> _history = [];
  int _historyIndex = -1;

  @override
  void initState() {
    super.initState();
    _originalText = widget.initialText;
    _keywordController = TextEditingController(text: _originalText);
  }

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  String _sanitizeAiText(String rawText) {
    String s = rawText;

    // 1) Remove label prefixes at the beginning of a line (case-insensitive, multiline)
    s = s.replaceAll(RegExp(r'^\s*(description|beschreibung|titel|title)\s*:?\s*', caseSensitive: false, multiLine: true), '');

    // 2) Remove technical blocks in curly and square brackets
    s = s.replaceAll(RegExp(r'\{[^}]*\}'), '');
    s = s.replaceAll(RegExp(r'\[[^\]]*\]'), '');

    // 3) Remove instructional text in parentheses (conservative approach)
    s = s.replaceAll(RegExp(r'\((Bitte .*?|Note: .*?|TODO: .*?)\)'), '');

    // 4) Remove list markers and markdown headers at the beginning of a line
    s = s.replaceAll(RegExp(r'^\s*#{1,6}\s+', multiLine: true), '');
    s = s.replaceAll(RegExp(r'^\s*[\-\*\]\d]+\)\s*', multiLine: true), '');

    // 5) Normalize whitespace
    s = s.replaceAll(RegExp(r'[ \t]+'), ' '); // Replace multiple spaces/tabs with a single space
    s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n'); // Reduce 3+ newlines to 2
    s = s.trim(); // Trim leading/trailing whitespace from the whole string

    return s;
  }

  Future<void> _generateText() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _previewText = '';
    });

    try {
      final prompt = '${widget.generationPrompt}\n\n"${_keywordController.text}"';
      final generatedRawText = await widget.aiService.generateMissionWithAi(
        prompt,
        systemPrompt: widget.systemPrompt,
        aiLanguage: widget.aiLanguage,
      );

      if (generatedRawText != null && generatedRawText.isNotEmpty) {
        final sanitized = _sanitizeAiText(generatedRawText);
        setState(() {
          _previewText = sanitized;
          if (_history.isEmpty || _history.last != sanitized) {
            _history.add(sanitized);
          }
          _historyIndex = _history.length - 1;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler bei KI-Generierung: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _resetKeywords() {
    setState(() {
      _keywordController.text = _originalText;
      _previewText = '';
      _history.clear();
      _historyIndex = -1;
    });
  }

  void _navigateHistory(int direction) {
    final newIndex = _historyIndex + direction;
    if (newIndex >= 0 && newIndex < _history.length) {
      setState(() {
        _historyIndex = newIndex;
        _previewText = _history[newIndex];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.dialogTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Stichworte:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _keywordController,
                maxLines: 5,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Gib hier Stichworte oder einen Rohtext ein...',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   OutlinedButton.icon(
                    onPressed: _resetKeywords,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _generateText,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Neu generieren'),
                  ),
                ],
              ),
              const Divider(height: 32),
              const Text('Vorschau:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_previewText.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_previewText),
                )
              else
                const Center(child: Text('Noch kein Text generiert.')),
              if (_history.length > 1) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios),
                      onPressed: _historyIndex > 0 ? () => _navigateHistory(-1) : null,
                    ),
                    Text('${_historyIndex + 1} / ${_history.length}'),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios),
                      onPressed: _historyIndex < _history.length - 1 ? () => _navigateHistory(1) : null,
                    ),
                  ],
                )
              ]
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: _previewText.isNotEmpty
              ? () => Navigator.of(context).pop(_previewText)
              : null,
          child: const Text('Übernehmen'),
        ),
      ],
    );
  }
}
