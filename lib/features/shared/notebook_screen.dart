// lib/features/shared/notebook_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt_progress.dart';

class NotebookScreen extends StatefulWidget {
  final HuntProgress huntProgress;

  const NotebookScreen({super.key, required this.huntProgress});

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  final _textController = TextEditingController();
  final _clueService = ClueService();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Füllt das Textfeld mit dem gespeicherten Inhalt.
    _textController.text = widget.huntProgress.notebookContent;

    // Startet den Listener für das automatische Speichern.
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel(); // Wichtig: Timer beim Verlassen aufräumen
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    super.dispose();
  }

  /// Wird bei jeder Textänderung aufgerufen.
  void _onTextChanged() {
    // Wenn ein Timer bereits läuft, wird er abgebrochen.
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Startet einen neuen Timer. Die Speicherung erfolgt erst, wenn der
    // Benutzer 1.5 Sekunden lang nicht mehr getippt hat.
    _debounce = Timer(const Duration(milliseconds: 1500), () {
      _saveNote();
    });
  }

  /// Speichert den aktuellen Notizbuch-Inhalt.
  Future<void> _saveNote() async {
    if (!mounted) return;

    widget.huntProgress.notebookContent = _textController.text;

    // Lade alle laufenden Spielstände
    final allProgress = await _clueService.loadOngoingProgress();
    // Aktualisiere den für diese Mission
    allProgress[widget.huntProgress.huntName] = widget.huntProgress;
    // Speichere alle zurück
    await _clueService.saveOngoingProgress(allProgress);
    
    // Kurzes Feedback für den Spieler
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notiz gespeichert.'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mein Notizbuch'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _textController,
          maxLines: null, // Erlaubt unbegrenzte Zeilen
          expands: true, // Füllt den gesamten verfügbaren Platz
          decoration: const InputDecoration(
            hintText: 'Hier kannst du deine Gedanken und Hinweise notieren...',
            border: InputBorder.none, // Kein sichtbarer Rand
          ),
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
      ),
    );
  }
}