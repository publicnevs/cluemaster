// lib/features/admin/admin_mission_control_screen.dart

import 'package:flutter/material.dart';
import 'dart:math';

import '../../core/services/clue_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/item.dart';
import 'admin_editor_screen.dart';
import 'admin_geofence_list_screen.dart';
import 'admin_item_list_screen.dart';

// Layout-Konstanten
const double _kNodeWidth = 148.0;
const double _kNodeHeight = 66.0;
const double _kHorizontalSpacing = 36.0;
const double _kVerticalSpacing = 68.0;
const double _kSectionSpacing = 120.0; // Abstand zwischen Haupt- und Nebensektionen
const EdgeInsets _kBoundary = EdgeInsets.all(2000.0); // Sicherer, endlicher Rand

class AdminMissionControlScreen extends StatefulWidget {
  final Hunt hunt;
  const AdminMissionControlScreen({super.key, required this.hunt});

  @override
  State<AdminMissionControlScreen> createState() => _AdminMissionControlScreenState();
}

class _AdminMissionControlScreenState extends State<AdminMissionControlScreen> {
  late Hunt _currentHunt;
  final ClueService _clueService = ClueService();
  final TransformationController _transformationController = TransformationController();

  Map<String, Offset> _nodePositions = {};
  _GraphAnalysis _analysis = const _GraphAnalysis();

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
    _calculateLayout();
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _calculateLayout() {
    final calculator = _HierarchicalLayoutCalculator(hunt: _currentHunt);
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

  Future<void> _refreshHunt() async {
    try {
      final allHunts = await _clueService.loadHunts();
      if (!mounted) return;
      
      final updatedHunt = allHunts.firstWhere(
        (h) => h.name == widget.hunt.name,
        orElse: () => _currentHunt,
      );
      
      setState(() {
        _currentHunt = updatedHunt;
        _calculateLayout();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Laden: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
        if (result.keys.first != code) {
          updatedClues.remove(code);
        }
        updatedClues.addAll(result);
        allHunts[index].clues = updatedClues;
        await _clueService.saveHunts(allHunts);
        await _refreshHunt();
      }
    }
  }

  Rect _getContentBounds(Map<String, Offset> positions) {
    if (positions.isEmpty) return Rect.fromLTWH(0, 0, 900, 600);
    
    double minX = double.infinity, minY = double.infinity;
    double maxX = -double.infinity, maxY = -double.infinity;
    
    positions.forEach((_, offset) {
      minX = min(minX, offset.dx);
      minY = min(minY, offset.dy);
      maxX = max(maxX, offset.dx + _kNodeWidth);
      maxY = max(maxY, offset.dy + _kNodeHeight);
    });
    
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  void _fitToContent(Size viewport) {
    if (_nodePositions.isEmpty || viewport.isEmpty) return;
    
    final contentBounds = _getContentBounds(_nodePositions).inflate(100.0);
    
    final scaleX = viewport.width / contentBounds.width;
    final scaleY = viewport.height / contentBounds.height;
    final scale = min(scaleX, scaleY) * 0.9;
    
    final scaledContentWidth = contentBounds.width * scale;
    final scaledContentHeight = contentBounds.height * scale;

    final translateX = (viewport.width - scaledContentWidth) / 2 - contentBounds.left * scale;
    final translateY = (viewport.height - scaledContentHeight) / 2 - contentBounds.top * scale;
    
    _transformationController.value = Matrix4.identity()
      ..translate(translateX, translateY)
      ..scale(scale);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Missionflow'),
        actions: [
          IconButton(
            icon: const Icon(Icons.fit_screen),
            tooltip: 'Auf Inhalt einpassen',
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
            onPressed: _refreshHunt,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // VERSCHOBEN: Statistiken jetzt oben
            _buildStatsSection(),
            const SizedBox(height: 24),

            _buildSectionHeader(context, Icons.alt_route, 'Mission Flow'),
            _buildFlowChart(),
            
            const SizedBox(height: 24),
            
            if (_analysis.unreachable.isNotEmpty ||
                _analysis.sinks.isNotEmpty ||
                _analysis.sources.isNotEmpty ||
                _analysis.cycles.isNotEmpty) ...[
              _buildAnalysisSection(),
              const SizedBox(height: 24),
            ],
            
            if (_currentHunt.geofenceTriggers.isNotEmpty) ...[
              _buildGeofenceSection(context),
              const SizedBox(height: 24),
            ],
            
            if (_currentHunt.items.isNotEmpty) ...[
              _buildItemsSection(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor, size: 28),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowChart() {
    final contentBounds = _getContentBounds(_nodePositions);
    final canvasSize = Size(contentBounds.width, contentBounds.height);

    return Container(
      height: 600,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade700),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 0.1,
        maxScale: 3.0,
        boundaryMargin: _kBoundary,
        child: Stack(
          children: [
            Positioned(
              left: contentBounds.left,
              top: contentBounds.top,
              child: SizedBox(
                width: canvasSize.width,
                height: canvasSize.height,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: canvasSize,
                      painter: _ConnectionPainter(
                        hunt: _currentHunt,
                        nodePositions: _nodePositions,
                        offset: Offset(-contentBounds.left, -contentBounds.top),
                      ),
                    ),
                    ..._nodePositions.entries.map((entry) {
                      final clue = _currentHunt.clues[entry.key];
                      if (clue == null) return const SizedBox.shrink();
                      return Positioned(
                        left: entry.value.dx - contentBounds.left,
                        top: entry.value.dy - contentBounds.top,
                        child: _FlowNode(
                          clue: clue,
                          onTap: () => _openEditor(clue.code),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Gesamt', _analysis.allNodes.length, Colors.blue.shade300),
            _buildStatItem('Start', _analysis.startNodes.length, Colors.green.shade300),
            _buildStatItem('Finale', _analysis.finalNodes.length, Colors.amber.shade300),
            _buildStatItem('Zyklen', _analysis.cycles.length, Colors.purple.shade300),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, Icons.analytics_outlined, 'Flow-Analyse'),
        if (_analysis.unreachable.isNotEmpty) ...[
          _buildAnalysisCard('Unerreichbare Stationen', _analysis.unreachable, Icons.block, Colors.red.shade400),
          const SizedBox(height: 8),
        ],
        if (_analysis.sinks.isNotEmpty) ...[
          _buildAnalysisCard('Sackgassen (ohne Ausgang)', _analysis.sinks, Icons.stop_circle_outlined, Colors.orange.shade400),
          const SizedBox(height: 8),
        ],
        if (_analysis.sources.isNotEmpty) ...[
          _buildAnalysisCard('Zusätzliche Startpunkte', _analysis.sources, Icons.play_circle_outline, Colors.lightGreen.shade400),
          const SizedBox(height: 8),
        ],
        if (_analysis.cycles.isNotEmpty) _buildCyclesCard(),
      ],
    );
  }

  Widget _buildAnalysisCard(String title, List<String> codes, IconData icon, Color color) {
    return Card(
      child: ExpansionTile(
        leading: Icon(icon, color: color),
        title: Text('$title (${codes.length})'),
        children: codes.map((code) {
          final clue = _currentHunt.clues[code];
          return ListTile(
            title: Text(clue?.name ?? code),
            subtitle: Text(code),
            trailing: const Icon(Icons.edit_note_outlined),
            onTap: () => _openEditor(code),
            dense: true,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCyclesCard() {
    return Card(
      child: ExpansionTile(
        leading: Icon(Icons.loop, color: Colors.purple.shade400),
        title: Text('Zyklen erkannt (${_analysis.cycles.length})'),
        children: _analysis.cycles.map((cycle) {
          return ListTile(
            title: Text(cycle.join(' → '), style: const TextStyle(fontFamily: 'monospace')),
            dense: true,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGeofenceSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, Icons.location_on_outlined, 'Geofence Trigger'),
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.location_searching_rounded),
            title: Text('Trigger (${_currentHunt.geofenceTriggers.length})'),
            children: [
              ..._currentHunt.geofenceTriggers.map((trigger) => ListTile(title: Text('ID: ${trigger.id}'), subtitle: Text(trigger.message), dense: true)),
              TextButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminGeofenceListScreen(hunt: _currentHunt))).then((_) => _refreshHunt()),
                icon: const Icon(Icons.edit),
                label: const Text('Bearbeiten'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemsSection(BuildContext context) {
    final allItems = _currentHunt.items.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, Icons.inventory_2_outlined, 'Items'),
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.inventory_2),
            title: Text('Alle Items (${allItems.length})'),
            children: [
              ...allItems.map((item) => ListTile(title: Text(item.name), subtitle: Text('ID: ${item.id}'), trailing: _getItemIcon(item), dense: true)),
              TextButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminItemListScreen(hunt: _currentHunt))).then((_) => _refreshHunt()),
                icon: const Icon(Icons.edit),
                label: const Text('Bearbeiten'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _getItemIcon(Item item) {
    switch (item.itemCategory) {
      case ItemCategory.REGULAR: return Icon(Icons.inventory, color: Colors.blue.shade300);
      case ItemCategory.INFO: return Icon(Icons.info_outline, color: Colors.green.shade300);
      case ItemCategory.INTERACTIVE: return Icon(Icons.construction, color: Colors.orange.shade300);
      default: return const Icon(Icons.help_outline, color: Colors.grey);
    }
  }
}

// =======================================================================
// GRAPH ANALYSIS & LAYOUT
// =======================================================================

class _GraphAnalysis {
  final Set<String> allNodes;
  final List<String> startNodes;
  final List<String> finalNodes;
  final List<String> connected;
  final List<String> isolated;
  final List<String> sources;
  final List<String> sinks;
  final List<String> unreachable;
  final List<List<String>> cycles;

  const _GraphAnalysis({
    this.allNodes = const {},
    this.startNodes = const [],
    this.finalNodes = const [],
    this.connected = const [],
    this.isolated = const [],
    this.sources = const [],
    this.sinks = const [],
    this.unreachable = const [],
    this.cycles = const [],
  });
}

class _LayoutResult {
  final Map<String, Offset> positions;
  final _GraphAnalysis analysis;
  const _LayoutResult({required this.positions, required this.analysis});
}

class _HierarchicalLayoutCalculator {
  final Hunt hunt;
  late final Map<String, Clue> _clues;
  late final Map<String, String> _normalizedNames;

  _HierarchicalLayoutCalculator({required this.hunt}) {
    _clues = hunt.clues;
    _normalizedNames = { for (var key in _clues.keys) key.toLowerCase(): key };
  }

  _LayoutResult calculate() {
    if (_clues.isEmpty) return const _LayoutResult(positions: {}, analysis: _GraphAnalysis());
    
    final graph = _buildGraph();
    final analysis = _analyzeGraph(graph);
    final positions = _calculatePositions(graph, analysis);

    return _LayoutResult(positions: positions, analysis: analysis);
  }

  Map<String, List<String>> _buildGraph() {
    final outgoing = <String, List<String>>{};
    for (final entry in _clues.entries) {
      final fromKey = entry.key;
      final clue = entry.value;
      final rawTargets = clue.isDecisionRiddle ? clue.decisionNextClueCodes ?? [] : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);
      outgoing[fromKey] = rawTargets.map((t) => _normalizedNames[t.toLowerCase()]).whereType<String>().toList();
    }
    return outgoing;
  }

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

    final startNodes = allNodes.where((n) => n.toLowerCase().contains('start')).toList();
    final finalNodes = allNodes.where((n) => _clues[n]?.isFinalClue ?? false).toList();
    
    final isolated = allNodes.where((n) => (inDegree[n] ?? 0) == 0 && (outDegree[n] ?? 0) == 0).toList();
    final sources = allNodes.where((n) => (inDegree[n] ?? 0) == 0 && (outDegree[n] ?? 0) > 0 && !startNodes.contains(n)).toList();
    final sinks = allNodes.where((n) => (outDegree[n] ?? 0) == 0 && (inDegree[n] ?? 0) > 0 && !finalNodes.contains(n)).toList();
    
    final reachable = <String>{};
    final primaryStartNode = startNodes.isNotEmpty ? startNodes.first : (sources.isNotEmpty ? sources.first : null);
    if (primaryStartNode != null) {
      _dfsReachable(primaryStartNode, graph, reachable);
    }

    final connected = reachable.toList();
    final unreachable = allNodes.difference(reachable).difference(isolated.toSet()).toList();
    final cycles = _findCycles(graph);

    return _GraphAnalysis(
      allNodes: allNodes,
      startNodes: startNodes,
      finalNodes: finalNodes,
      connected: connected,
      isolated: isolated,
      sources: sources,
      sinks: sinks,
      unreachable: unreachable,
      cycles: cycles,
    );
  }

  void _dfsReachable(String node, Map<String, List<String>> graph, Set<String> visited) {
    if (!visited.add(node)) return;
    for (final neighbor in graph[node] ?? []) {
      _dfsReachable(neighbor, graph, visited);
    }
  }

  List<List<String>> _findCycles(Map<String, List<String>> graph) {
    final cycles = <List<String>>[];
    final visiting = <String>{};
    final visited = <String>{};

    void dfs(String node, List<String> path) {
      visiting.add(node);
      path.add(node);
      for (final neighbor in graph[node] ?? []) {
        if (visiting.contains(neighbor)) {
          final cycleStart = path.indexOf(neighbor);
          cycles.add([...path.sublist(cycleStart), neighbor]);
        } else if (!visited.contains(neighbor)) {
          dfs(neighbor, path);
        }
      }
      path.removeLast();
      visiting.remove(node);
      visited.add(node);
    }

    for (final node in graph.keys) {
      if (!visited.contains(node)) dfs(node, []);
    }
    return cycles;
  }

  Map<String, Offset> _calculatePositions(Map<String, List<String>> graph, _GraphAnalysis analysis) {
    final positions = <String, Offset>{};
    final visited = <String>{};
    double currentY = 0;
    double currentX = 0;

    final roots = [...analysis.startNodes, ...analysis.sources];
    for (var root in roots) {
      if (!visited.contains(root)) {
        final componentVisited = <String>{};
        final width = _recursiveLayout(root, 0, 0, positions, componentVisited, graph);
        _addPositions(positions, componentVisited, currentX, currentY);
        visited.addAll(componentVisited);
        currentY += _getMaxYForComponent(componentVisited, positions) + _kSectionSpacing;
      }
    }

    final remaining = analysis.allNodes.difference(visited);
    if (remaining.isNotEmpty) {
       final isolatedLayout = _layoutGrid(remaining.toList(), currentX, currentY);
       positions.addAll(isolatedLayout);
    }

    return positions;
  }

  double _recursiveLayout(String node, double x, double y, Map<String, Offset> positions, Set<String> visited, Map<String, List<String>> graph) {
    if (visited.contains(node)) return 0;
    visited.add(node);

    final children = (graph[node] ?? []).where((child) => !visited.contains(child)).toList();
    double childrenWidth = 0;

    if (children.isEmpty) {
      positions[node] = Offset(x, y);
      return _kNodeWidth;
    }

    for (final child in children) {
      final childWidth = _recursiveLayout(child, x + childrenWidth, y + _kNodeHeight + _kVerticalSpacing, positions, visited, graph);
      childrenWidth += childWidth + _kHorizontalSpacing;
    }
    childrenWidth = max(0, childrenWidth - _kHorizontalSpacing);

    final selfX = x + childrenWidth / 2 - _kNodeWidth / 2;
    positions[node] = Offset(selfX, y);

    return max(_kNodeWidth, childrenWidth);
  }

  Map<String, Offset> _layoutGrid(List<String> nodes, double startX, double startY) {
    final positions = <String, Offset>{};
    const nodesPerRow = 5;
    final sortedNodes = List<String>.from(nodes)..sort();
    for (int i = 0; i < sortedNodes.length; i++) {
      final row = i ~/ nodesPerRow;
      final col = i % nodesPerRow;
      positions[sortedNodes[i]] = Offset(startX + col * (_kNodeWidth + _kHorizontalSpacing), startY + row * (_kNodeHeight + _kVerticalSpacing));
    }
    return positions;
  }

  void _addPositions(Map<String, Offset> target, Set<String> component, double offsetX, double offsetY) {
    for (var key in component) {
      if (target.containsKey(key)) {
        target[key] = target[key]!.translate(offsetX, offsetY);
      }
    }
  }

  double _getMaxYForComponent(Set<String> component, Map<String, Offset> positions) {
    if (component.isEmpty) return 0;
    return component.map((c) => positions[c]?.dy ?? 0).reduce(max);
  }
}

// Node Widget
class _FlowNode extends StatelessWidget {
  final Clue clue;
  final VoidCallback onTap;
  const _FlowNode({required this.clue, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _kNodeWidth,
      height: _kNodeHeight,
      child: InkWell(
        onTap: onTap,
        child: Card(
          color: _color(),
          elevation: 3,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                (clue.name != null && clue.name!.isNotEmpty) ? clue.name! : clue.code,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _color() {
    if (clue.code.toLowerCase().contains('start')) return Colors.green.shade800;
    if (clue.isFinalClue) return Colors.amber.shade800;
    if (clue.isDecisionRiddle) return Colors.teal.shade800;
    return Colors.grey.shade800;
  }
}

// Connection Painter
class _ConnectionPainter extends CustomPainter {
  final Hunt hunt;
  final Map<String, Offset> nodePositions;
  final Map<String, String> _normalizedNames;
  final Offset offset;

  _ConnectionPainter({required this.hunt, required this.nodePositions, this.offset = Offset.zero})
      : _normalizedNames = { for (var key in hunt.clues.keys) key.toLowerCase(): key };

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.grey.shade600..strokeWidth = 1.5..style = PaintingStyle.stroke;
    final arrowPaint = Paint()..color = Colors.grey.shade600..style = PaintingStyle.fill;

    for (final entry in hunt.clues.entries) {
      final clue = entry.value;
      final startPosAbs = nodePositions[clue.code];
      if (startPosAbs == null) continue;
      final startPos = startPosAbs + offset;

      final rawTargets = clue.isDecisionRiddle ? clue.decisionNextClueCodes ?? [] : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);
      final targets = rawTargets.map((t) => _normalizedNames[t.toLowerCase()]).whereType<String>().toList();

      for (final target in targets) {
        final endPosAbs = nodePositions[target];
        if (endPosAbs == null) continue;
        final endPos = endPosAbs + offset;

        final p1 = Offset(startPos.dx + _kNodeWidth / 2, startPos.dy + _kNodeHeight);
        final p2 = Offset(endPos.dx + _kNodeWidth / 2, endPos.dy);
        
        canvas.drawLine(p1, p2, paint);

        final dX = p2.dx - p1.dx, dY = p2.dy - p1.dy;
        final angle = atan2(dY, dX);
        const arrowSize = 8.0;
        
        final path = Path()
          ..moveTo(p2.dx - arrowSize * cos(angle - pi / 6), p2.dy - arrowSize * sin(angle - pi / 6))
          ..lineTo(p2.dx, p2.dy)
          ..lineTo(p2.dx - arrowSize * cos(angle + pi / 6), p2.dy - arrowSize * sin(angle + pi / 6))
          ..close();
        canvas.drawPath(path, arrowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
