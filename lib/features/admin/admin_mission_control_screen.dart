// lib/features/admin/admin_mission_control_screen.dart

import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import 'package:vector_math/vector_math_64.dart' as math hide Colors;

import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import 'state/hunt_provider.dart';
import 'package:clue_master/features/admin/admin_editor_screen.dart';
import 'state/clue_editor_model.dart';

// Kompakte Layout-Konstanten
const double _kNodeWidth = 140.0;
const double _kNodeHeight = 60.0;
const double _kGridSpacingX = 180.0;
const double _kGridSpacingY = 80.0;
const double _kPadding = 40.0;

class AdminMissionControlScreen extends StatefulWidget {
  const AdminMissionControlScreen({super.key});

  @override
  State<AdminMissionControlScreen> createState() =>
      _AdminMissionControlScreenState();
}

class _AdminMissionControlScreenState extends State<AdminMissionControlScreen> {
  final TransformationController _transformationController =
      TransformationController();

  Map<String, Offset> _nodePositions = {};
  _GraphAnalysis _analysis = const _GraphAnalysis();
  Hunt? _currentHunt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final huntProvider = Provider.of<HuntProvider>(context);
    if (_currentHunt != huntProvider.hunt) {
      _currentHunt = huntProvider.hunt;
      _calculateLayout();
    }
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _calculateLayout() {
    if (_currentHunt == null) return;
    final calculator = _OptimizedLayoutCalculator(hunt: _currentHunt!);
    final result = calculator.calculate();

    setState(() {
      _nodePositions = result.positions;
      _analysis = result.analysis;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final view = context.size;
        if (view != null) {
          _fitToContent(view);
        }
      }
    });
  }

  Future<void> _openEditor(String code) async {
    final huntProvider = Provider.of<HuntProvider>(context, listen: false);
    await Navigator.push<Map<String, Clue>>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: huntProvider,
          child: ChangeNotifierProvider(
            create: (_) => ClueEditorModel()
              ..initialize(huntProvider.hunt.clues[code]!),
            child: AdminEditorScreen(
              hunt: huntProvider.hunt,
              codeToEdit: code,
              existingCodes: huntProvider.hunt.clues.keys.toList(),
            ),
          ),
        ),
      ),
    );//
  }

  Rect _getContentBounds(Map<String, Offset> positions) {
    if (positions.isEmpty) return const Rect.fromLTWH(0, 0, 900, 600);

    double minX = double.infinity, minY = double.infinity;
    double maxX = -double.infinity, maxY = -double.infinity;

    positions.forEach((_, offset) {
      minX = min(minX, offset.dx);
      minY = min(minY, offset.dy);
      maxX = max(maxX, offset.dx + _kNodeWidth);
      maxY = max(maxY, offset.dy + _kNodeHeight);
    });

    return Rect.fromLTRB(
        minX - _kPadding, minY - _kPadding, maxX + _kPadding, maxY + _kPadding);
  }

  void _fitToContent(Size viewport) {
    if (_nodePositions.isEmpty || viewport.isEmpty) return;

    final contentBounds = _getContentBounds(_nodePositions);

    final scaleX = viewport.width / contentBounds.width;
    final scaleY = viewport.height / contentBounds.height;
    final scale = min(scaleX, scaleY) * 0.85;

    final scaledContentWidth = contentBounds.width * scale;
    final scaledContentHeight = contentBounds.height * scale;

    final translateX =
        (viewport.width - scaledContentWidth) / 2 - contentBounds.left * scale;
    final translateY = (viewport.height - scaledContentHeight) / 2 -
        contentBounds.top * scale;

    _transformationController.value = Matrix4.identity()
      ..setTranslation(math.Vector3(translateX, translateY, 0.0))
      ..scale(scale, scale, scale);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Missionflow'),
        actions: [
          IconButton(
            icon: const Icon(Icons.center_focus_strong),
            tooltip: 'Zentrieren',
            onPressed: () {
              final view = context.size;
              if (view != null) {
                _fitToContent(view);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Aktualisieren',
            onPressed: _calculateLayout,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.black.withAlpha((255 * 0.05).round()),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCompactStat(
                    'Stationen', _analysis.allNodes.length, Colors.blue.shade300),
                _buildCompactStat(
                    'Start', _analysis.startNodes.length, Colors.green.shade300),
                _buildCompactStat(
                    'Finale', _analysis.finalNodes.length, Colors.amber.shade300),
                if (_analysis.unreachable.isNotEmpty)
                  _buildCompactStat(
                      'Fehler', _analysis.unreachable.length, Colors.red.shade300),
              ],
            ),
          ),
          Expanded(child: _buildOptimizedFlowChart()),
        ],
      ),
    );
  }

  Widget _buildCompactStat(String label, int value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value.toString(),
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  Widget _buildOptimizedFlowChart() {
    if (_nodePositions.isEmpty) {
      return const Center(child: Text('Keine Stationen vorhanden.'));
    }

    final contentBounds = _getContentBounds(_nodePositions);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade700),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 0.2,
        maxScale: 2.0,
        constrained: false,
        child: SizedBox(
          width: contentBounds.width,
          height: contentBounds.height,
          child: Stack(
            children: [
              CustomPaint(
                size: Size(contentBounds.width, contentBounds.height),
                painter: _OptimizedConnectionPainter(
                  hunt: _currentHunt!,
                  nodePositions: _nodePositions,
                  contentBounds: contentBounds,
                  geofenceTriggers: _currentHunt!.geofenceTriggers, // New
                ),
              ),
              ..._nodePositions.entries.map((entry) {
                final clue = _currentHunt!.clues[entry.key];
                if (clue == null) return const SizedBox.shrink();

                return Positioned(
                  left: entry.value.dx - contentBounds.left,
                  top: entry.value.dy - contentBounds.top,
                  child: _OptimizedFlowNode(
                    clue: clue,
                    isProblematic: _analysis.unreachable.contains(entry.key),
                    onTap: () => _openEditor(clue.code),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

// =======================================================================
// OPTIMIERTE LAYOUT-BERECHNUNG
// =======================================================================

class _OptimizedLayoutCalculator {
  final Hunt hunt;
  late final Map<String, Clue> _clues;
  late final Map<String, String> _normalizedNames;

  _OptimizedLayoutCalculator({required this.hunt}) {
    _clues = hunt.clues;
    _normalizedNames = {for (var key in _clues.keys) key.toLowerCase(): key};
  }

  _LayoutResult calculate() {
    if (_clues.isEmpty) {
      return const _LayoutResult(positions: {}, analysis: _GraphAnalysis());
    }
    
    final graph = _buildGraph();
    final analysis = _analyzeGraph(graph);
    final positions = _calculateSimpleGridLayout(graph, analysis);

    return _LayoutResult(positions: positions, analysis: analysis);
  }

  Map<String, List<String>> _buildGraph() {
    final outgoing = <String, List<String>>{};
    for (final entry in _clues.entries) {
      final fromKey = entry.key;
      final clue = entry.value;
      final rawTargets = clue.isDecisionRiddle 
          ? clue.decisionNextClueCodes ?? [] 
          : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);
      outgoing[fromKey] = rawTargets
          .map((t) => _normalizedNames[t.toLowerCase()])
          .whereType<String>()
          .toList();
    }
    return outgoing;
  }

  _GraphAnalysis _analyzeGraph(Map<String, List<String>> graph) {
    final allNodes = _clues.keys.toSet();
    final inDegree = <String, int>{for (final node in allNodes) node: 0};
    final outDegree = <String, int>{};

    // Berechne In- und Out-Degree
    for (final entry in graph.entries) {
      outDegree[entry.key] = entry.value.length;
      for (final target in entry.value) {
        inDegree[target] = (inDegree[target] ?? 0) + 1;
      }
    }

    final startNodes = allNodes.where((n) => 
        n.toLowerCase().contains('start') || (inDegree[n] ?? 0) == 0).toList();
    final finalNodes = allNodes.where((n) => 
        _clues[n]?.isFinalClue ?? false).toList();
    
    final unreachable = <String>[];
    final reachable = <String>{};
    
    // Einfache Erreichbarkeitsanalyse
    if (startNodes.isNotEmpty) {
      _dfsReachable(startNodes.first, graph, reachable);
      unreachable.addAll(allNodes.difference(reachable));
    }

    return _GraphAnalysis(
      allNodes: allNodes,
      startNodes: startNodes,
      finalNodes: finalNodes,
      connected: reachable.toList(),
      unreachable: unreachable,
    );
  }

  void _dfsReachable(String node, Map<String, List<String>> graph, Set<String> visited) {
    if (!visited.add(node)) return;
    for (final neighbor in graph[node] ?? []) {
      _dfsReachable(neighbor, graph, visited);
    }
  }

  // VEREINFACHTES GRID-LAYOUT anstelle der komplexen Hierarchie
  Map<String, Offset> _calculateSimpleGridLayout(
    Map<String, List<String>> graph, 
    _GraphAnalysis analysis
  ) {
    final positions = <String, Offset>{};
    final sortedNodes = <String>[];
    
    // 1. Start-Knoten zuerst
    sortedNodes.addAll(analysis.startNodes);
    
    // 2. Verbundene Knoten in BFS-Reihenfolge
    final visited = Set<String>.from(analysis.startNodes);
    final queue = List<String>.from(analysis.startNodes);
    
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      final children = graph[current] ?? [];
      
      for (final child in children) {
        if (!visited.contains(child)) {
          visited.add(child);
          queue.add(child);
          sortedNodes.add(child);
        }
      }
    }
    
    // 3. Unverbundene Knoten am Ende
    for (final node in analysis.allNodes) {
      if (!visited.contains(node)) {
        sortedNodes.add(node);
      }
    }

    // 4. Arrange in optimal grid
    const nodesPerRow = 4;
    for (int i = 0; i < sortedNodes.length; i++) {
      final row = i ~/ nodesPerRow;
      final col = i % nodesPerRow;
      
      positions[sortedNodes[i]] = Offset(
        col * _kGridSpacingX,
        row * _kGridSpacingY,
      );
    }

    return positions;
  }
}

// =======================================================================
// OPTIMIERTE UI-KOMPONENTEN
// =======================================================================

class _OptimizedFlowNode extends StatelessWidget {
  final Clue clue;
  final bool isProblematic;
  final VoidCallback onTap;
  
  const _OptimizedFlowNode({
    required this.clue, 
    required this.isProblematic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _kNodeWidth,
      height: _kNodeHeight,
      child: Material(
        color: _getNodeColor(),
        elevation: 2,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  clue.name?.isNotEmpty == true ? clue.name! : clue.code,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12, 
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (isProblematic)
                  const Icon(Icons.warning, color: Colors.orange, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getNodeColor() {
    if (isProblematic) return Colors.red.shade700;
    if (clue.code.toLowerCase().contains('start')) return Colors.green.shade700;
    if (clue.isFinalClue) return Colors.amber.shade700;
    if (clue.isDecisionRiddle) return Colors.purple.shade700;
    return Colors.grey.shade700;
  }
}

class _OptimizedConnectionPainter extends CustomPainter {
  final Hunt hunt;
  final Map<String, Offset> nodePositions;
  final Map<String, String> _normalizedNames;
  final Rect contentBounds;
  final List<GeofenceTrigger> geofenceTriggers; // New

  _OptimizedConnectionPainter({
    required this.hunt, 
    required this.nodePositions,
    required this.contentBounds,
    required this.geofenceTriggers, // New
  }) : _normalizedNames = {for (var key in hunt.clues.keys) key.toLowerCase(): key};

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade500
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    final arrowPaint = Paint()
      ..color = Colors.grey.shade500
      ..style = PaintingStyle.fill;

    // Draw connections between clues
    for (final entry in hunt.clues.entries) {
      final clue = entry.value;
      final startPos = nodePositions[clue.code];
      if (startPos == null) continue;

      final rawTargets = clue.isDecisionRiddle 
          ? clue.decisionNextClueCodes ?? [] 
          : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);
      
      final targets = rawTargets
          .map((t) => _normalizedNames[t.toLowerCase()])
          .whereType<String>()
          .toList();

      for (final target in targets) {
        final endPos = nodePositions[target];
        if (endPos == null) continue;

        // Berechne Verbindungslinien von Zentrum zu Zentrum
        final startCenter = Offset(
          startPos.dx - contentBounds.left + _kNodeWidth / 2,
          startPos.dy - contentBounds.top + _kNodeHeight / 2,
        );
        
        final endCenter = Offset(
          endPos.dx - contentBounds.left + _kNodeWidth / 2,
          endPos.dy - contentBounds.top + _kNodeHeight / 2,
        );
        
        // Zeichne Linie
        canvas.drawLine(startCenter, endCenter, paint);
        
        // Zeichne Pfeilspitze
        _drawArrowHead(canvas, startCenter, endCenter, arrowPaint);
      }
    }

    // Draw Geofences
    final geofencePaint = Paint()
      ..color = Colors.blue.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    final geofenceBorderPaint = Paint()
      ..color = Colors.blue.shade700
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (final geofence in geofenceTriggers) {
      // For simplicity, we'll place geofences relative to the top-left of the content bounds
      // In a real-world scenario, you'd map LatLng to screen coordinates.
      // For now, let's just place them in a grid or relative to existing nodes.
      // For visualization, we'll use a dummy position for now.
      // A more sophisticated layout would be needed for accurate placement.
      final geofenceCenter = Offset(
        contentBounds.width / 2 + (geofence.latitude * 100) - contentBounds.left, // Dummy calculation
        contentBounds.height / 2 + (geofence.longitude * 100) - contentBounds.top, // Dummy calculation
      );

      canvas.drawCircle(geofenceCenter, geofence.radius, geofencePaint);
      canvas.drawCircle(geofenceCenter, geofence.radius, geofenceBorderPaint);

      // Draw geofence ID
      final textSpan = TextSpan(
        text: geofence.id,
        style: const TextStyle(color: Colors.white, fontSize: 10),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        geofenceCenter - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }
  
  void _drawArrowHead(Canvas canvas, Offset start, Offset end, Paint paint) {
    final direction = (end - start).direction;
    const arrowSize = 8.0;
    
    final arrowP1 = Offset(
      end.dx - arrowSize * cos(direction - pi / 6),
      end.dy - arrowSize * sin(direction - pi / 6),
    );
    
    final arrowP2 = Offset(
      end.dx - arrowSize * cos(direction + pi / 6),
      end.dy - arrowSize * sin(direction + pi / 6),
    );
    
    final path = Path()
      ..moveTo(arrowP1.dx, arrowP1.dy)
      ..lineTo(end.dx, end.dy)
      ..lineTo(arrowP2.dx, arrowP2.dy)
      ..close();
      
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// =======================================================================
// DATENKLASSEN (vereinfacht)
// =======================================================================

class _GraphAnalysis {
  final Set<String> allNodes;
  final List<String> startNodes;
  final List<String> finalNodes;
  final List<String> connected;
  final List<String> unreachable;

  const _GraphAnalysis({
    this.allNodes = const {},
    this.startNodes = const [],
    this.finalNodes = const [],
    this.connected = const [],
    this.unreachable = const [],
  });
}

class _LayoutResult {
  final Map<String, Offset> positions;
  final _GraphAnalysis analysis;
  const _LayoutResult({required this.positions, required this.analysis});
}