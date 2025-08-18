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
  final Set<String> _processedNodesInPath = {};

  final TransformationController _transformationController = TransformationController();

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  Future<void> _refreshHunt() async {
    final allHunts = await _clueService.loadHunts();
    if (mounted) {
      setState(() {
        _currentHunt = allHunts.firstWhere((h) => h.name == widget.hunt.name, orElse: () => _currentHunt);
      });
    }
  }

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
    _processedNodesInPath.clear();
    final clues = _currentHunt.clues;
    
    final allCodes = clues.keys.toSet();
    final connectedCodes = <String>{};
    
    String? startCode;
    final upperCaseCodes = clues.keys.map((k) => k.toUpperCase()).toList();
    final originalCodes = clues.keys.toList();
    int startIndex = upperCaseCodes.indexOf('STARTX');
    if (startIndex == -1) {
       startIndex = upperCaseCodes.indexOf('START');
    }

    if (startIndex != -1) {
      startCode = originalCodes[startIndex];
    } else if (clues.isNotEmpty) {
      startCode = _currentHunt.clueOrder.isNotEmpty ? _currentHunt.clueOrder.first : clues.keys.first;
    }
    
    if (startCode != null) {
      _collectConnectedNodes(startCode, clues, connectedCodes);
    }

    final unlinkedCodes = allCodes.difference(connectedCodes).toList();
    final unlinkedGeofences = _currentHunt.geofenceTriggers.where((g) => g.rewardClueCode == null || g.rewardClueCode!.isEmpty).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Flow – ${_currentHunt.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_out_map),
            tooltip: 'Ansicht zurücksetzen',
            onPressed: () => _transformationController.value = Matrix4.identity(),
          ),
        ],
      ),
      body: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 0.2,
        maxScale: 2.5,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionHeader(context, 'Haupt-Ablauf', Icons.timeline),
              _FlowHeaderCard(hunt: _currentHunt),
              if (startCode != null) ...[
                _ConnectorLine(),
                _buildNodeForItem(context, startCode, clues),
              ] else
                const Card(child: ListTile(title: Text('Keine Stationen gefunden.'))),

              if (unlinkedCodes.isNotEmpty) ...[
                _buildSectionHeader(context, 'Unverbundene Stationen', Icons.link_off_outlined),
                ...unlinkedCodes.map((code) => _FlowNodeCard(
                  code: code, 
                  clue: clues[code]!, 
                  onOpen: () => _openEditor(code)
                )).toList(),
              ],
              
              if (unlinkedGeofences.isNotEmpty) ...[
                _buildSectionHeader(context, 'Unverbundene Geofences', Icons.location_on_outlined),
                ...unlinkedGeofences.map((g) => _buildGeofenceCard(g)).toList(),
              ],
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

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
          Row(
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
    await Navigator.push(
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
    _refreshHunt();
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 32.0, bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[400]),
          const SizedBox(width: 12),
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
        subtitle: Text('Radius ${g.radius}m'),
        trailing: const Icon(Icons.edit_note_outlined),
        dense: true,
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

class _FlowHeaderCard extends StatelessWidget {
  final Hunt hunt;
  const _FlowHeaderCard({required this.hunt});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withOpacity(0.3),
      child: const ListTile(
        leading: Icon(Icons.flag_outlined, color: Colors.greenAccent),
        title: Text('Mission Start'),
        dense: true,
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
    final bool isDeadEnd = !clue.isFinalClue && 
                           (clue.nextClueCode == null || clue.nextClueCode!.isEmpty) && 
                           !clue.isDecisionRiddle;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: clue.isDecisionRiddle ? Colors.teal : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        child: Row(
          children: [
            Icon(_getIconForClueType(clue), color: clue.isDecisionRiddle ? Colors.teal : Colors.white70),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(clue.name ?? code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  if (isDeadEnd)
                    const Text('Sackgasse!', style: TextStyle(color: Colors.orangeAccent, fontSize: 11))
                  else
                    _buildStatusIcons(clue),
                ],
              ),
            ),
            IconButton(icon: const Icon(Icons.edit_note_outlined, size: 22), onPressed: onOpen),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatusIcons(Clue clue) {
    return Row(
      children: [
        if (clue.isRiddle)
          const Icon(Icons.extension_outlined, size: 14, color: Colors.amber),
        if (clue.isGpsRiddle)
          const Padding(
            padding: EdgeInsets.only(left: 4.0),
            child: Icon(Icons.location_on_outlined, size: 14, color: Colors.lightBlueAccent),
          ),
        if (clue.requiredItemId != null)
          const Padding(
            padding: EdgeInsets.only(left: 4.0),
            child: Icon(Icons.vpn_key_outlined, size: 14, color: Colors.grey),
          ),
        if (clue.rewardItemId != null)
          const Padding(
            padding: EdgeInsets.only(left: 4.0),
            child: Icon(Icons.card_giftcard_outlined, size: 14, color: Colors.greenAccent),
          ),
      ],
    );
  }

  IconData _getIconForClueType(Clue c) {
    if (c.isFinalClue) return Icons.emoji_events_outlined;
    if (c.isDecisionRiddle) return Icons.alt_route;
    switch (c.type) {
      case 'image': return Icons.image_outlined;
      case 'audio': return Icons.audiotrack_outlined;
      case 'video': return Icons.movie_outlined;
      default: return Icons.description_outlined;
    }
  }
}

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
        dense: true,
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
                  label: Text(label!, style: const TextStyle(fontSize: 10)),
                  backgroundColor: isError ? Colors.red.withOpacity(0.3) : Colors.black.withOpacity(0.3),
                  avatar: isError ? const Icon(Icons.warning_amber_rounded, size: 14, color: Colors.redAccent) : null,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact,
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
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), paint);
    canvas.drawLine(Offset(0, 0), Offset(size.width, 0), paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
