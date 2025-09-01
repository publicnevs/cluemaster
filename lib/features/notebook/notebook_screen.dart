import "dart:async";
import 'package:clue_master/features/clue/clue_detail_screen.dart';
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
          // NEU: Optimierte Farben für bessere Lesbarkeit
          indicatorColor: Colors.amber,
          labelColor: Colors.amber,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(icon: Icon(Icons.history), text: 'Missions-Logbuch'),
            Tab(icon: Icon(Icons.edit_note), text: 'Meine Notizen'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMissionLogTab(),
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
    final List<dynamic> allDiscoverables = [
      ...widget.hunt.clues.values,
      ...widget.hunt.geofenceTriggers
    ];

    final List<dynamic> discoveredItems = allDiscoverables.where((item) {
      if (item is Clue) return item.hasBeenViewed;
      if (item is GeofenceTrigger) return widget.huntProgress.triggeredGeofenceIds.contains(item.id);
      return false;
    }).toList();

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

    final totalDiscoverableCount = widget.hunt.clues.length + widget.hunt.geofenceTriggers.length;
    final undiscoveredCount = totalDiscoverableCount - discoveredItems.length;

    if (discoveredItems.isEmpty && undiscoveredCount <= 0) {
      return const Center(child: Text('Das Logbuch ist noch leer.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: discoveredItems.length + undiscoveredCount,
      itemBuilder: (context, index) {
        if (index < discoveredItems.length) {
          final item = discoveredItems[index];
          if (item is Clue) {
            return _buildClueLogEntry(item);
          }
          if (item is GeofenceTrigger) {
            return _buildGeofenceLogEntry(item);
          }
        }
        return _buildUndiscoveredEntry();
      },
    );
  }

  // NEU: Eigene Methode für Stations-Einträge
  Widget _buildClueLogEntry(Clue clue) {
    // Logik zur Erstellung des Untertitels (wie im alten Logbuch)
    Widget subtitleWidget;
    final baseStyle = TextStyle(color: Colors.grey[400]);
    final highlightStyle = TextStyle(color: Colors.amber[300], fontStyle: FontStyle.italic);

    if (clue.isDecisionRiddle) {
      subtitleWidget = Text('Nächster Schritt: Mehrere Optionen', style: highlightStyle);
    } else if (clue.solved && clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty) {
      subtitleWidget = Text('Nächster Code: ${clue.nextClueCode}', style: highlightStyle);
    } else if (clue.solved && !clue.isFinalClue) {
      subtitleWidget = Text('Nächster Code: Unbekannt', style: baseStyle.copyWith(color: Colors.orangeAccent));
    } else {
      subtitleWidget = Text(
        clue.question ?? clue.description ?? clue.content,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }

    final hasContent = clue.notebookEntry != null && clue.notebookEntry!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        key: PageStorageKey(clue.code),
        initiallyExpanded: _isExpanded[clue.code] ?? false,
        onExpansionChanged: hasContent ? (isExpanding) {
          setState(() => _isExpanded[clue.code] = isExpanding);
        } : null,
        leading: const Icon(Icons.flag_outlined, color: Colors.amber),
        title: Text(clue.name ?? 'Station: ${clue.code}', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: subtitleWidget,
        // NEU: Button zum Reinspringen in die Station
        trailing: IconButton(
          icon: const Icon(Icons.open_in_new),
          tooltip: 'Station ansehen',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ClueDetailScreen(
                  hunt: widget.hunt,
                  clue: clue,
                  huntProgress: widget.huntProgress,
                  isLocationTrackingActive: false, // In der Rückschau ist Tracking immer aus
                ),
              ),
            );
          },
        ),
        children: hasContent ? [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              clue.notebookEntry!,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
        ] : [],
      ),
    );
  }
  
  // NEU: Eigene Methode für Geofence-Einträge
  Widget _buildGeofenceLogEntry(GeofenceTrigger trigger) {
    final hasContent = trigger.notebookEntry != null && trigger.notebookEntry!.isNotEmpty;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        key: PageStorageKey(trigger.id),
        initiallyExpanded: _isExpanded[trigger.id] ?? false,
        onExpansionChanged: hasContent ? (isExpanding) {
          setState(() => _isExpanded[trigger.id] = isExpanding);
        } : null,
        leading: const Icon(Icons.location_on_outlined, color: Colors.amber),
        title: Text('Ort entdeckt: ${trigger.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(trigger.message, maxLines: 1, overflow: TextOverflow.ellipsis),
        children: hasContent ? [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              trigger.notebookEntry!,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
        ] : [],
      ),
    );
  }


  Widget _buildUndiscoveredEntry() {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Theme.of(context).colorScheme.onSurface.withAlpha(10),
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


