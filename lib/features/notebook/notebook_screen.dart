import "dart:async";
import 'package:flutter/material.dart';
import '../../data/models/hunt.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/repositories/hunt_repository.dart';

class NotebookScreen extends StatefulWidget {
  // NEU: Benötigt jetzt das ganze Hunt-Objekt für die Logik
  final Hunt hunt;
  final HuntProgress huntProgress;

  const NotebookScreen({
    super.key,
    required this.hunt,
    required this.huntProgress,
  });

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _manualNotesController;
  final HuntRepository _huntRepository = HuntRepository();

  // Hält den Zustand der aufgeklappten Einträge im Logbuch
  final Map<String, bool> _isExpanded = {};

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
    widget.huntProgress.manualNotes = _manualNotesController.text;
    final allProgress = await _huntRepository.loadOngoingProgress();
    allProgress[widget.huntProgress.huntName] = widget.huntProgress;
    await _huntRepository.saveOngoingProgress(allProgress);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notizen gespeichert!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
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
            // NEU: Angepasste Tab-Namen
            Tab(icon: Icon(Icons.history), text: 'Missions-Logbuch'),
            Tab(icon: Icon(Icons.edit_note), text: 'Meine Notizen'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMissionLogTab(), // NEU: Der dynamische Logbuch-Tab
          _buildManualNotesTab(),
        ],
      ),
    );
  }

  Widget _buildManualNotesTab() {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _manualNotesController,
              maxLines: null,
              expands: true,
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

  Widget _buildMissionLogTab() {
    // 1. Alle entdeckbaren Elemente sammeln
    final List<dynamic> allDiscoverables = [
      ...widget.hunt.clues.values,
      ...widget.hunt.geofenceTriggers
    ];

    // 2. Entdeckte Elemente filtern und sortieren
    final List<dynamic> discoveredItems = allDiscoverables.where((item) {
      if (item is Clue) return item.hasBeenViewed;
      if (item is GeofenceTrigger) return widget.huntProgress.triggeredGeofenceIds.contains(item.id);
      return false;
    }).toList();

    // Sortierung: STARTX immer zuerst, dann nach viewedTimestamp
    discoveredItems.sort((a, b) {
      if (a is Clue && a.code.toUpperCase() == 'STARTX') return -1;
      if (b is Clue && b.code.toUpperCase() == 'STARTX') return 1;
      
      DateTime? timeA = (a is Clue) ? a.viewedTimestamp : null;
      DateTime? timeB = (b is Clue) ? b.viewedTimestamp : null;

      if (timeA == null && timeB == null) return 0;
      if (timeA == null) return 1;
      if (timeB == null) return -1;
      return timeA.compareTo(timeB);
    });

    // 3. Anzahl der unentdeckten Elemente berechnen
    final totalDiscoverableCount = widget.hunt.clues.length + widget.hunt.geofenceTriggers.length;
    final undiscoveredCount = totalDiscoverableCount - discoveredItems.length;

    if (discoveredItems.isEmpty && undiscoveredCount <= 0) {
      return const Center(child: Text('Das Logbuch ist noch leer.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: discoveredItems.length + undiscoveredCount,
      itemBuilder: (context, index) {
        // Entdeckte Elemente anzeigen
        if (index < discoveredItems.length) {
          final item = discoveredItems[index];
          if (item is Clue) {
            return _buildLogEntry(
              key: item.code,
              title: item.name ?? 'Station: ${item.code}',
              icon: Icons.flag_outlined,
              content: item.notebookEntry,
            );
          }
          if (item is GeofenceTrigger) {
            return _buildLogEntry(
              key: item.id,
              title: 'Ort entdeckt: ${item.id}',
              icon: Icons.location_on_outlined,
              content: item.notebookEntry,
            );
          }
        }
        // Platzhalter für unentdeckte Elemente anzeigen
        return _buildUndiscoveredEntry();
      },
    );
  }

  Widget _buildLogEntry({
    required String key,
    required String title,
    required IconData icon,
    String? content,
  }) {
    // Wenn kein Inhalt zum Ausklappen da ist, zeige ein einfaches ListTile
    if (content == null || content.isEmpty) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: Icon(icon, color: Colors.amber),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      );
    }

    // Ansonsten, zeige ein ExpansionTile
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        key: PageStorageKey(key),
        initiallyExpanded: _isExpanded[key] ?? false,
        onExpansionChanged: (isExpanding) {
          setState(() {
            _isExpanded[key] = isExpanding;
          });
        },
        leading: Icon(icon, color: Colors.amber),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              content,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUndiscoveredEntry() {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.grey.withOpacity(0.1),
      child: ListTile(
        leading: Icon(Icons.question_mark, color: Colors.grey.shade600),
        title: Text(
          'Unentdeckter Eintrag',
          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade600),
        ),
      ),
    );
  }
}
