import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/repositories/hunt_repository.dart';

class NotebookScreen extends StatefulWidget {
  final HuntProgress huntProgress;

  const NotebookScreen({super.key, required this.huntProgress});

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _manualNotesController;
  final HuntRepository _huntRepository = HuntRepository();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _manualNotesController = TextEditingController(text: widget.huntProgress.manualNotes);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _manualNotesController.dispose();
    super.dispose();
  }

  Future<void> _saveManualNotes() async {
    // 1. Update das lokale Progress-Objekt
    widget.huntProgress.manualNotes = _manualNotesController.text;

    // 2. Lade den aktuellen Stand aller laufenden Missionen
    final allProgress = await _huntRepository.loadOngoingProgress();
    allProgress[widget.huntProgress.huntName] = widget.huntProgress;

    // 3. Speichere alles zurück auf die Festplatte
    await _huntRepository.saveOngoingProgress(allProgress);

    // 4. Gib dem Spieler Feedback
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notizen gespeichert!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      // Entfernt den Fokus vom Textfeld, damit die Tastatur verschwindet
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notizbuch'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.edit_note), text: 'Meine Notizen'),
            Tab(icon: Icon(Icons.book_outlined), text: 'Logbuch'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildManualNotesTab(),
          _buildAutomaticLogTab(),
        ],
      ),
    );
  }

  // Tab 1: Manuelle Notizen
  Widget _buildManualNotesTab() {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _manualNotesController,
              maxLines: null, // Erlaubt unendlich viele Zeilen
              expands: true, // Füllt den verfügbaren Platz
              decoration: const InputDecoration(
                hintText: 'Hier kannst du deine Gedanken und Hinweise notieren...', 
                border: InputBorder.none,
              ),
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: _saveManualNotes,
            icon: const Icon(Icons.save),
            label: const Text('Notizen speichern'),
          ),
        ),
      ],
    );
  }

  // Tab 2: Automatisches Logbuch
  Widget _buildAutomaticLogTab() {
    final entries = widget.huntProgress.automaticLogEntries;

    if (entries.isEmpty) {
      return const Center(
        child: Text(
          'Das Logbuch ist noch leer.\nGelöste Rätsel erscheinen hier.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
        ),
      );
    }

    // Zeigt die neuesten Einträge oben an
    final reversedEntries = entries.reversed.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: reversedEntries.length,
      itemBuilder: (context, index) {
        final entry = reversedEntries[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry['station'] ?? 'Unbekannte Station',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                ),
                const Divider(height: 16),
                Text(
                  entry['entry'] ?? 'Kein Eintrag.',
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
