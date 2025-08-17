// lib/features/admin/admin_flow_screen.dart
import 'package:clue_master/core/services/clue_service.dart';
import 'package:flutter/material.dart';
import '../../data/models/hunt.dart';
import '../../data/models/clue.dart';
import '../admin/admin_editor_screen.dart';
import 'admin_geofence_editor_screen.dart';

class AdminFlowScreen extends StatefulWidget {
  final Hunt hunt;
  const AdminFlowScreen({super.key, required this.hunt});

  @override
  State<AdminFlowScreen> createState() => _AdminFlowScreenState();
}

class _AdminFlowScreenState extends State<AdminFlowScreen> {
  late Hunt _currentHunt;
  final ClueService _clueService = ClueService();
  final Set<String> _processedNodesInPath = {}; // Verhindert Endlosschleifen bei Zirkelbezügen

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
  }

  Future<void> _refreshHunt() async {
    final allHunts = await _clueService.loadHunts();
    if (mounted) {
      setState(() {
        _currentHunt = allHunts.firstWhere((h) => h.name == widget.hunt.name, orElse: () => _currentHunt);
      });
    }
  }

  // ===== NEU: Hilfsfunktion, um alle verbundenen Stationen zu sammeln =====
  void _collectConnectedNodes(String? currentNode, Map<String, Clue> clues, Set<String> visited) {
    if (currentNode == null || currentNode.isEmpty || !clues.containsKey(currentNode) || visited.contains(currentNode)) {
      return;
    }

    visited.add(currentNode);
    final clue = clues[currentNode]!;

    if (clue.isDecisionRiddle && clue.decisionNextClueCodes != null) {
      for (final nextCode in clue.decisionNextClueCodes!) {
        _collectConnectedNodes(nextCode, clues, visited);
      }
    } else if (clue.nextClueCode != null) {
      _collectConnectedNodes(clue.nextClueCode, clues, visited);
    }
  }

  @override
  Widget build(BuildContext context) {
    _processedNodesInPath.clear(); // Wichtig: Bei jedem Neuaufbau zurücksetzen
    final clues = _currentHunt.clues;
    
    // ===== GEÄNDERT: Logik zur Identifizierung von verbundenen und losen Stationen =====
    final allCodes = clues.keys.toSet();
    final connectedCodes = <String>{};
    
    // Finde den expliziten Startpunkt
    String? startCode;
    final upperCaseCodes = clues.keys.map((k) => k.toUpperCase()).toList();
    final originalCodes = clues.keys.toList();
    int startIndex = upperCaseCodes.indexOf('START');
    if (startIndex != -1) {
      startCode = originalCodes[startIndex];
    } else if (clues.isNotEmpty) {
      // Fallback, wenn kein "START" definiert ist
      startCode = clues.keys.first;
    }
    
    // Sammle alle vom Startpunkt erreichbaren Stationen
    if (startCode != null) {
      _collectConnectedNodes(startCode, clues, connectedCodes);
    }

    final unlinkedCodes = allCodes.difference(connectedCodes).toList();
    final unlinkedGeofences = _currentHunt.geofenceTriggers.where((g) => g.rewardClueCode == null || g.rewardClueCode!.isEmpty).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Flow – ${_currentHunt.name}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Haupt-Flow
          _FlowHeaderCard(hunt: _currentHunt),
          _ConnectorLine(),
          if (startCode != null)
            _buildNodeForItem(context, startCode, clues)
          else
            const Card(child: ListTile(title: Text('Keine Stationen gefunden.'))),

          // Sektion für lose, unverbundene Stationen
          if (unlinkedCodes.isNotEmpty) ...[
            _buildSectionHeader(context, 'Unverbundene Stationen', Icons.link_off_outlined),
            for (final code in unlinkedCodes)
              _buildNodeForItem(context, code, clues),
          ],
          
          // Sektion für lose Geofences
          if (unlinkedGeofences.isNotEmpty) ...[
            _buildSectionHeader(context, 'Geofences ohne Zuordnung', Icons.location_on_outlined),
            for (final g in unlinkedGeofences)
              _buildGeofenceCard(g),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // Logik, um zwischen normalen Stationen und Verzweigungen zu unterscheiden
  Widget _buildNodeForItem(BuildContext context, String code, Map<String, Clue> clues) {
    if (_processedNodesInPath.contains(code)) {
      return _ErrorNodeCard(code: code, message: 'Zirkelbezug entdeckt!');
    }
    _processedNodesInPath.add(code);

    final clue = clues[code];
    if (clue == null) {
      return _ErrorNodeCard(code: code, message: 'Station nicht gefunden!');
    }

    final bool isBranching = clue.isDecisionRiddle && (clue.decisionNextClueCodes?.isNotEmpty ?? false);

    Widget nodeWidget;

    if (isBranching) {
      nodeWidget = Column(
        children: [
          _FlowNodeCard(code: code, clue: clue, onOpen: () => _openEditor(code)),
          _BranchConnector(),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final branchCode in clue.decisionNextClueCodes!)
                  Expanded(
                    child: Column(
                      children: [
                        _BranchLine(),
                        _buildNodeForItem(context, branchCode, clues),
                      ],
                    ),
                  )
              ],
            ),
          ),
        ],
      );
    } else {
      nodeWidget = Column(
        children: [
          _FlowNodeCard(code: code, clue: clue, onOpen: () => _openEditor(code)),
          if (!clue.isFinalClue) ...[
             _ConnectorLine(
              label: clue.nextClueCode,
              isError: clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty && !clues.containsKey(clue.nextClueCode),
            ),
            if (clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty)
              _buildNodeForItem(context, clue.nextClueCode!, clues)
          ]
        ],
      );
    }
    
    _processedNodesInPath.remove(code);
    return nodeWidget;
  }

  Future<void> _openEditor(String code) async {
    final result = await Navigator.push<Map<String, Clue>>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminEditorScreen(
          hunt: _currentHunt,
          codeToEdit: code,
          existingClue: _currentHunt.clues[code],
          existingCodes: _currentHunt.clues.keys.toList(),
        ),
      ),
    );

    if (result != null && mounted) {
      final allHunts = await _clueService.loadHunts();
      final index = allHunts.indexWhere((h) => h.name == _currentHunt.name);
      if (index != -1) {
        final updatedClues = Map<String, Clue>.from(allHunts[index].clues);
        if (code != result.keys.first) {
          updatedClues.remove(code);
        }
        updatedClues.addAll(result);
        allHunts[index].clues = updatedClues;
        await _clueService.saveHunts(allHunts);
        await _refreshHunt();
      }
    }
  }

  // ===== NEUE HELFER-WIDGETS =====
  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0, bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[400]),
          const SizedBox(width: 8),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }

  Widget _buildGeofenceCard(GeofenceTrigger g) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.location_on_outlined, color: Colors.cyan),
        title: Text(g.id),
        subtitle: Text('Radius ${g.radius} m · ${g.latitude.toStringAsFixed(5)}, ${g.longitude.toStringAsFixed(5)}'),
        trailing: const Icon(Icons.edit),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => AdminGeofenceEditorScreen(
              existingTrigger: g,
              hunt: _currentHunt,
              onSave: (trigger) { /* Logik zum Speichern hier */ },
              existingTriggerIds: _currentHunt.geofenceTriggers.map((e) => e.id).toList(),
            ),
          )).then((_) => _refreshHunt());
        },
      ),
    );
  }
}


// --- UI HELFER WIDGETS ---

class _FlowHeaderCard extends StatelessWidget {
  final Hunt hunt;
  const _FlowHeaderCard({required this.hunt});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withOpacity(0.3),
      child: ListTile(
        leading: const Icon(Icons.flag_outlined, color: Colors.greenAccent),
        title: const Text('Mission Start'),
        subtitle: Text(hunt.briefingText?.isNotEmpty == true ? 'Briefing vorhanden' : 'Kein Briefing'),
      ),
    );
  }
}

class _FlowNodeCard extends StatelessWidget {
  final String code;
  final Clue clue;
  final VoidCallback onOpen;
  const _FlowNodeCard({required this.code, required this.clue, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    // ===== NEU: Warnung für Sackgassen =====
    final bool isDeadEnd = !clue.isFinalClue && 
                           (clue.nextClueCode == null || clue.nextClueCode!.isEmpty) && 
                           (clue.decisionNextClueCodes == null || clue.decisionNextClueCodes!.isEmpty);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: clue.isDecisionRiddle ? Colors.teal : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_iconForClue(clue), size: 30),
              title: Text(code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text(_subtitleForClue(clue)),
              trailing: IconButton(icon: const Icon(Icons.edit_note_outlined), onPressed: onOpen),
            ),
            if (isDeadEnd)
              _WarningRow(text: 'Sackgasse! Führt zu keiner weiteren Station.'),
          ],
        ),
      ),
    );
  }
  
  // ... (Rest der _FlowNodeCard Methoden bleiben gleich) ...
  IconData _iconForClue(Clue c) {
    if (c.isFinalClue) return Icons.emoji_events_outlined;
    if (c.isGpsRiddle) return Icons.explore_outlined;
    if (c.isDecisionRiddle) return Icons.alt_route;
    if (c.isRiddle) return Icons.extension_outlined;
    switch (c.type) {
      case 'image': return Icons.image_outlined;
      case 'audio': return Icons.audiotrack_outlined;
      case 'video': return Icons.movie_outlined;
      default: return Icons.description_outlined;
    }
  }

  String _subtitleForClue(Clue c) {
    final parts = <String>[];
    parts.add('Typ: ${c.type}');
    if (c.isRiddle) parts.add('Rätsel');
    if (c.requiredItemId != null) parts.add('braucht: ${c.requiredItemId}');
    if (c.rewardItemId != null) parts.add('gibt: ${c.rewardItemId}');
    return parts.join(' · ');
  }
}

// ===== NEU: Widget für Warnungen =====
class _WarningRow extends StatelessWidget {
  final String text;
  const _WarningRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.orangeAccent, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ... (Rest der Datei: _ErrorNodeCard, Verbindungs-Widgets etc. bleiben unverändert) ...
class _ErrorNodeCard extends StatelessWidget {
  final String code;
  final String message;
  const _ErrorNodeCard({required this.code, required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red.withOpacity(0.2),
      child: ListTile(
        leading: const Icon(Icons.error_outline, color: Colors.redAccent),
        title: Text('Fehler bei Station: $code'),
        subtitle: Text(message),
      ),
    );
  }
}

class _ConnectorLine extends StatelessWidget {
  final String? label;
  final bool isError;
  const _ConnectorLine({this.label, this.isError = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      alignment: Alignment.center,
      child: CustomPaint(
        painter: _LinePainter(isError: isError),
        child: Center(
          child: (label != null && label!.isNotEmpty)
              ? Chip(
                  label: Text(label!),
                  backgroundColor: isError ? Colors.red.withOpacity(0.3) : Colors.black.withOpacity(0.3),
                  avatar: isError ? const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.redAccent) : null,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                )
              : null,
        ),
      ),
    );
  }
}

class _BranchConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      alignment: Alignment.center,
      child: CustomPaint(
        painter: _LinePainter(),
      ),
    );
  }
}

class _BranchLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      alignment: Alignment.center,
      child: CustomPaint(
        painter: _BranchLinePainter(),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final bool isError;
  _LinePainter({this.isError = false});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isError ? Colors.redAccent : Colors.grey[700]!
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BranchLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[700]!
      ..strokeWidth = 1.5;
    // Vertikale Linie
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), paint);
    // Horizontale Linie
    canvas.drawLine(Offset(0, 0), Offset(size.width, 0), paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}