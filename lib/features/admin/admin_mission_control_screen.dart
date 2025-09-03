import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import 'package:vector_math/vector_math_64.dart' as math hide Colors;

import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import './state/hunt_provider.dart';
import './state/desktop_editor_provider.dart';

const double _kNodeWidth = 140.0;
const double _kNodeHeight = 60.0;
const double _kGridSpacingX = 180.0;
const double _kGridSpacingY = 100.0;
const double _kPadding = 40.0;
const double _kLinkHandleSize = 20.0;

/// Ein Bildschirm, der den Ablauf einer Mission als interaktives Flussdiagramm anzeigt.
///
/// Dieser Bildschirm ermöglicht es Administratoren, die Verbindungen zwischen
/// den Stationen visuell zu erfassen, neue Verbindungen per Drag-and-Drop zu
/// erstellen und den allgemeinen Zustand des Graphen (z.B. Start- und Endpunkte)
/// zu analysieren.
class AdminMissionControlScreen extends StatefulWidget {
  /// Erstellt eine Instanz von [AdminMissionControlScreen].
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

  // Zustand für den Verknüpfungsvorgang
  String? _linkingStartNodeCode;
  Offset? _linkingStartOffset;
  Offset? _linkingCurrentDragOffset;
  String? _linkingHoverTargetNodeCode;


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

  /// Berechnet das Layout des Graphen und aktualisiert den Zustand.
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

  /// Berechnet die Gesamtgrenzen des Grapheninhalts.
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

  /// Passt die Ansicht des [InteractiveViewer] an, um den gesamten Graphen anzuzeigen.
  void _fitToContent(Size viewport) {
    if (_nodePositions.isEmpty || viewport.isEmpty) return;
    final contentBounds = _getContentBounds(_nodePositions);
    final scaleX = viewport.width / contentBounds.width;
    final scaleY = viewport.height / contentBounds.height;
    final scale = min(scaleX, scaleY) * 0.85;
    final scaledContentWidth = contentBounds.width * scale;
    final scaledContentHeight = contentBounds.height * scale;
    final translateX = (viewport.width - scaledContentWidth) / 2 - contentBounds.left * scale;
    final translateY = (viewport.height - scaledContentHeight) / 2 - contentBounds.top * scale;
    _transformationController.value = Matrix4.identity()
      ..setTranslation(math.Vector3(translateX, translateY, 0.0))
      ..scale(scale, scale, 1.0);
  }
  
  /// Zeigt ein Kontextmenü für einen Knoten an.
  void _showContextMenu(BuildContext context, TapDownDetails details, Clue clue) {
    final huntProvider = context.read<HuntProvider>();
    final desktopProvider = context.read<DesktopEditorProvider>();
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    
    showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(details.globalPosition.dx, details.globalPosition.dy, 30, 30),
        Offset.zero & overlay.size,
      ),
      items: <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'edit',
          child: ListTile(leading: Icon(Icons.edit_note_outlined), title: Text('Bearbeiten')),
        ),
        const PopupMenuItem<String>(
          value: 'duplicate',
          child: ListTile(leading: Icon(Icons.copy_outlined), title: Text('Duplizieren')),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'delete',
          child: ListTile(leading: Icon(Icons.delete_outline, color: Colors.redAccent), title: Text('Löschen', style: TextStyle(color: Colors.redAccent))),
        ),
      ],
    ).then((String? value) {
      if (value == null) return;
      switch (value) {
        case 'edit':
          desktopProvider.selectClue(clue);
          break;
        case 'duplicate':
          huntProvider.duplicateStation(clue);
          break;
        case 'delete':
          _confirmDelete(context, clue, huntProvider);
          break;
      }
    });
  }

  /// Zeigt einen Bestätigungsdialog vor dem Löschen einer Station an.
  Future<void> _confirmDelete(BuildContext context, Clue clue, HuntProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Station löschen?'),
        content: Text('Möchtest du die Station "${clue.name ?? clue.code}" wirklich endgültig löschen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Abbrechen')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Löschen', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      provider.deleteStation(clue.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.black.withValues(alpha: 0.05),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCompactStat('Stationen', _analysis.allNodes.length, Colors.blue.shade300),
                _buildCompactStat('Start', _analysis.startNodes.length, Colors.green.shade300),
                _buildCompactStat('Finale', _analysis.finalNodes.length, Colors.amber.shade300),
                if (_analysis.unreachable.isNotEmpty)
                  _buildCompactStat('Fehler', _analysis.unreachable.length, Colors.red.shade300),
              ],
            ),
          ),
          Expanded(child: _buildOptimizedFlowChart()),
        ],
      ),
       floatingActionButton: FloatingActionButton(
        onPressed: () {
          final view = context.size;
          if (view != null) {
            _fitToContent(view);
          }
        },
        tooltip: 'Ansicht zentrieren',
        child: const Icon(Icons.center_focus_strong),
      ),
    );
  }

  /// Baut ein kompaktes Statistik-Widget für die Kopfzeile.
  Widget _buildCompactStat(String label, int value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value.toString(), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  /// Behandelt den Start des Ziehens einer neuen Verknüpfung von einem Knoten.
  void _onLinkDragStart(String code, Offset startPosition) {
    final RenderBox box = context.findRenderObject() as RenderBox;
    final localPosition = box.globalToLocal(startPosition);
    final Matrix4 inverseMatrix = Matrix4.inverted(_transformationController.value);
    final untransformedPosition = MatrixUtils.transformPoint(inverseMatrix, localPosition);

    setState(() {
      _linkingStartNodeCode = code;
      _linkingStartOffset = untransformedPosition;
      _linkingCurrentDragOffset = untransformedPosition;
    });
  }

  /// Aktualisiert die Position der "Live"-Verknüpfungslinie während des Ziehens.
  void _onLinkDragUpdate(Offset newPosition) {
    if (_linkingStartNodeCode == null) return;
    
    final RenderBox box = context.findRenderObject() as RenderBox;
    final localPosition = box.globalToLocal(newPosition);
    final Matrix4 inverseMatrix = Matrix4.inverted(_transformationController.value);
    final untransformedPosition = MatrixUtils.transformPoint(inverseMatrix, localPosition);

    String? hoverTarget;
    _nodePositions.forEach((code, offset) {
      if (code == _linkingStartNodeCode) return;
      final nodeRect = Rect.fromLTWH(offset.dx, offset.dy, _kNodeWidth, _kNodeHeight);
      if (nodeRect.contains(untransformedPosition)) {
        hoverTarget = code;
      }
    });

    setState(() {
      _linkingCurrentDragOffset = untransformedPosition;
      _linkingHoverTargetNodeCode = hoverTarget;
    });
  }

  /// Behandelt das Ende des Ziehens einer Verknüpfung.
  ///
  /// Wenn über einem gültigen Zielknoten losgelassen wird, wird die Verknüpfung erstellt.
  void _onLinkDragEnd() {
    if (_linkingStartNodeCode != null && _linkingHoverTargetNodeCode != null) {
      context.read<HuntProvider>().updateNextClueCode(_linkingStartNodeCode!, _linkingHoverTargetNodeCode!);
    }
    setState(() {
      _linkingStartNodeCode = null;
      _linkingStartOffset = null;
      _linkingCurrentDragOffset = null;
      _linkingHoverTargetNodeCode = null;
    });
  }

  /// Baut das Haupt-Widget für das Flussdiagramm.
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
        child: DragTarget<String>(
          builder: (context, candidateData, rejectedData) {
            return SizedBox(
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
                      linkingStartOffset: _linkingStartOffset,
                      linkingEndOffset: _linkingCurrentDragOffset,
                    ),
                  ),
                  ..._nodePositions.entries.map((entry) {
                    final clue = _currentHunt!.clues[entry.key];
                    if (clue == null) return const SizedBox.shrink();

                    return Positioned(
                      left: entry.value.dx - contentBounds.left,
                      top: entry.value.dy - contentBounds.top,
                      child: Draggable<String>(
                        data: clue.code,
                        feedback: _OptimizedFlowNode(
                          clue: clue, 
                          isProblematic: false, 
                          isFeedback: true,
                          onSecondaryTapDown: (details) {},
                          onLinkDragStart: (details) {},
                          onLinkDragUpdate: (details) {},
                          onLinkDragEnd: () {},
                        ),
                        onDragEnd: (details) {},
                        child: _OptimizedFlowNode(
                          clue: clue,
                          isProblematic: _analysis.unreachable.contains(entry.key),
                          isHoverTarget: _linkingHoverTargetNodeCode == clue.code,
                          onTap: () => context.read<DesktopEditorProvider>().selectClue(clue),
                          onLinkDragStart: (details) => _onLinkDragStart(clue.code, details.globalPosition),
                          onLinkDragUpdate: (details) => _onLinkDragUpdate(details.globalPosition),
                          onLinkDragEnd: () => _onLinkDragEnd(),
                          onSecondaryTapDown: (details) => _showContextMenu(context, details, clue),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
          onAcceptWithDetails: (details) {
            final code = details.data;
            final localPosition = (context.findRenderObject() as RenderBox).globalToLocal(details.offset);
            final Matrix4 inverseMatrix = Matrix4.inverted(_transformationController.value);
            final untransformedPosition = MatrixUtils.transformPoint(inverseMatrix, localPosition);
            setState(() {
              _nodePositions[code] = Offset(
                untransformedPosition.dx - (_kNodeWidth / 2) + contentBounds.left,
                untransformedPosition.dy - (_kNodeHeight / 2) + contentBounds.top,
              );
            });
          },
        ),
      ),
    );
  }
}

/// Eine Hilfsklasse zur Berechnung des Layouts für das Flussdiagramm.
class _OptimizedLayoutCalculator {
  final Hunt hunt;
  late final Map<String, Clue> _clues;
  late final Map<String, String> _normalizedNames;

  _OptimizedLayoutCalculator({required this.hunt}) {
    _clues = hunt.clues;
    _normalizedNames = {for (var key in _clues.keys) key.toLowerCase(): key};
  }

  /// Berechnet die Positionen der Knoten und analysiert den Graphen.
  _LayoutResult calculate() {
    if (_clues.isEmpty) {
      return const _LayoutResult(positions: {}, analysis: _GraphAnalysis());
    }
    
    final graph = _buildGraph();
    final analysis = _analyzeGraph(graph);
    final positions = _calculateSimpleGridLayout(graph, analysis);

    return _LayoutResult(positions: positions, analysis: analysis);
  }

  /// Erstellt eine Adjazenzliste des Graphen.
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

  /// Analysiert den Graphen, um Start-, End- und unerreichbare Knoten zu finden.
  _GraphAnalysis _analyzeGraph(Map<String, List<String>> graph) {
    final allNodes = _clues.keys.toSet();
    final inDegree = <String, int>{for (final node in allNodes) node: 0};
    final outDegree = <String, int>{};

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

  /// Eine Tiefensuche, um alle erreichbaren Knoten vom Startpunkt aus zu finden.
  void _dfsReachable(String node, Map<String, List<String>> graph, Set<String> visited) {
    if (!visited.add(node)) return;
    for (final neighbor in graph[node] ?? []) {
      _dfsReachable(neighbor, graph, visited);
    }
  }

  /// Berechnet die Positionen der Knoten in einem einfachen Rasterlayout.
  Map<String, Offset> _calculateSimpleGridLayout(
    Map<String, List<String>> graph, 
    _GraphAnalysis analysis
  ) {
    final positions = <String, Offset>{};
    final sortedNodes = <String>[];
    
    sortedNodes.addAll(analysis.startNodes);
    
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
    
    for (final node in analysis.allNodes) {
      if (!visited.contains(node)) {
        sortedNodes.add(node);
      }
    }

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

/// Ein Widget, das einen einzelnen Knoten im Flussdiagramm darstellt.
class _OptimizedFlowNode extends StatelessWidget {
  final Clue clue;
  final bool isProblematic;
  final bool isHoverTarget;
  final bool isFeedback;
  final VoidCallback? onTap;
  final Function(TapDownDetails) onSecondaryTapDown;
  final Function(DragStartDetails) onLinkDragStart;
  final Function(DragUpdateDetails) onLinkDragUpdate;
  final Function() onLinkDragEnd;
  
  const _OptimizedFlowNode({
    required this.clue, 
    required this.isProblematic,
    this.isHoverTarget = false,
    this.isFeedback = false,
    this.onTap,
    required this.onSecondaryTapDown,
    required this.onLinkDragStart,
    required this.onLinkDragUpdate,
    required this.onLinkDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    final nodeColor = isFeedback ? Colors.blue.withValues(alpha: 0.5) : _getNodeColor();
    
    return SizedBox(
      width: _kNodeWidth,
      height: _kNodeHeight,
      child: GestureDetector(
        onTap: onTap,
        onSecondaryTapDown: onSecondaryTapDown,
        child: Material(
          color: nodeColor,
          elevation: isFeedback ? 8 : 2,
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (isHoverTarget)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.cyanAccent, width: 3),
                    ),
                  ),
                ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    clue.name?.isNotEmpty == true ? clue.name! : clue.code,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              if (isProblematic)
                const Positioned(top: 2, left: 2, child: Icon(Icons.warning, color: Colors.orange, size: 16)),
              
              if (!clue.isFinalClue)
                Positioned(
                  right: -_kLinkHandleSize / 2,
                  top: (_kNodeHeight - _kLinkHandleSize) / 2,
                  child: GestureDetector(
                    onPanStart: onLinkDragStart,
                    onPanUpdate: onLinkDragUpdate,
                    onPanEnd: (details) => onLinkDragEnd(),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: Container(
                        width: _kLinkHandleSize,
                        height: _kLinkHandleSize,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade300,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5)
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Bestimmt die Farbe des Knotens basierend auf seinem Status.
  Color _getNodeColor() {
    if (isProblematic) return Colors.red.shade700;
    if (clue.code.toLowerCase().contains('start')) return Colors.green.shade700;
    if (clue.isFinalClue) return Colors.amber.shade700;
    if (clue.isDecisionRiddle) return Colors.purple.shade700;
    return Colors.grey.shade700;
  }
}

/// Ein [CustomPainter] zum Zeichnen der Verbindungen zwischen den Knoten.
class _OptimizedConnectionPainter extends CustomPainter {
  final Hunt hunt;
  final Map<String, Offset> nodePositions;
  final Map<String, String> _normalizedNames;
  final Rect contentBounds;
  final Offset? linkingStartOffset;
  final Offset? linkingEndOffset;

  _OptimizedConnectionPainter({
    required this.hunt, 
    required this.nodePositions,
    required this.contentBounds,
    this.linkingStartOffset,
    this.linkingEndOffset,
  }) : _normalizedNames = {for (var key in hunt.clues.keys) key.toLowerCase(): key};

  @override
  void paint(Canvas canvas, Size size) {
    final defaultPaint = Paint()
      ..color = Colors.grey.shade500
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    final decisionPaint = Paint()
      ..color = Colors.purple.shade300
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final defaultArrowPaint = Paint()
      ..color = Colors.grey.shade500
      ..style = PaintingStyle.fill;
    
    final decisionArrowPaint = Paint()
      ..color = Colors.purple.shade300
      ..style = PaintingStyle.fill;

    for (final entry in hunt.clues.entries) {
      final clue = entry.value;
      final startPos = nodePositions[clue.code];
      if (startPos == null) continue;

      final isDecision = clue.isDecisionRiddle;
      final paint = isDecision ? decisionPaint : defaultPaint;
      final arrowPaint = isDecision ? decisionArrowPaint : defaultArrowPaint;

      final rawTargets = isDecision 
          ? clue.decisionNextClueCodes ?? [] 
          : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);
      
      final targets = rawTargets
          .map((t) => _normalizedNames[t.toLowerCase()])
          .whereType<String>()
          .toList();

      for (final target in targets) {
        final endPos = nodePositions[target];
        if (endPos == null) continue;

        final startCenter = Offset(
          startPos.dx - contentBounds.left + _kNodeWidth,
          startPos.dy - contentBounds.top + _kNodeHeight / 2,
        );
        
        final endCenter = Offset(
          endPos.dx - contentBounds.left,
          endPos.dy - contentBounds.top + _kNodeHeight / 2,
        );
        
        canvas.drawLine(startCenter, endCenter, paint);
        _drawArrowHead(canvas, startCenter, endCenter, arrowPaint);
      }
    }
    
    if (linkingStartOffset != null && linkingEndOffset != null) {
      final livePaint = Paint()
        ..color = Colors.cyanAccent
        ..strokeWidth = 3.0
        ..style = PaintingStyle.stroke;
      
      final startPoint = Offset(
        linkingStartOffset!.dx - contentBounds.left,
        linkingStartOffset!.dy - contentBounds.top,
      );
      final endPoint = Offset(
        linkingEndOffset!.dx - contentBounds.left,
        linkingEndOffset!.dy - contentBounds.top,
      );

      canvas.drawLine(startPoint, endPoint, livePaint);
    }
  }
  
  /// Zeichnet eine Pfeilspitze am Ende einer Verbindungslinie.
  void _drawArrowHead(Canvas canvas, Offset start, Offset end, Paint paint) {
    final direction = (end - start).direction;
    const arrowSize = 8.0;
    const arrowAngle = pi / 6;
    
    final p1 = end + Offset.fromDirection(direction + pi - arrowAngle, arrowSize);
    final p2 = end + Offset.fromDirection(direction + pi + arrowAngle, arrowSize);
    
    final path = Path()..moveTo(end.dx, end.dy)..lineTo(p1.dx, p1.dy)..lineTo(p2.dx, p2.dy)..close();
      
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Eine Datenklasse, die das Ergebnis der Graphenanalyse enthält.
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

/// Eine Datenklasse, die das Ergebnis der Layout-Berechnung enthält.
class _LayoutResult {
  final Map<String, Offset> positions;
  final _GraphAnalysis analysis;
  const _LayoutResult({required this.positions, required this.analysis});
}