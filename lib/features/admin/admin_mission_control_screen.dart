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
const EdgeInsets _kBoundary = EdgeInsets.all(1200.0);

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
    
    // Ansicht nach dem Build anpassen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final canvas = _canvasSize(_nodePositions);
        final view = context.size;
        if (view != null) {
          _fitToContent(canvas, view);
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

  Size _canvasSize(Map<String, Offset> positions) {
    if (positions.isEmpty) return const Size(900, 600);
    
    double minX = double.infinity, minY = double.infinity;
    double maxX = -double.infinity, maxY = -double.infinity;
    
    positions.forEach((_, offset) {
      minX = min(minX, offset.dx);
      minY = min(minY, offset.dy);
      maxX = max(maxX, offset.dx + _kNodeWidth);
      maxY = max(maxY, offset.dy + _kNodeHeight);
    });
    
    const padding = 200.0; // Padding um den Inhalt
    return Size(
      max(900, maxX - minX + padding * 2),
      max(600, maxY - minY + padding * 2),
    );
  }

  void _fitToContent(Size canvas, Size viewport) {
    if (canvas.width <= 0 || canvas.height <= 0 || viewport.isEmpty) return;
    
    final scaleX = viewport.width / canvas.width;
    final scaleY = viewport.height / canvas.height;
    final scale = min(scaleX, scaleY) * 0.9;
    
    final contentBounds = _canvasSize(_nodePositions);
    final minX = _nodePositions.values.map((p) => p.dx).reduce(min);
    final minY = _nodePositions.values.map((p) => p.dy).reduce(min);

    final translateX = (viewport.width - (contentBounds.width - 200) * scale) / 2 - minX * scale;
    final translateY = (viewport.height - (contentBounds.height - 200) * scale) / 2 - minY * scale;
    
    _transformationController.value = Matrix4.identity()
      ..translate(translateX, translateY)
      ..scale(scale);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mission Control - ${_currentHunt.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.fit_screen),
            tooltip: 'Auf Inhalt einpassen',
            onPressed: () {
              final canvas = _canvasSize(_nodePositions);
              final view = context.size;
              if (view != null) {
                _fitToContent(canvas, view);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out_map),
            tooltip: 'Ansicht zurücksetzen',
            onPressed: () => _transformationController.value = Matrix4.identity(),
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
            _buildSectionHeader(context, Icons.alt_route, 'Mission Flow'),
            _buildFlowChart(),
            
            const SizedBox(height: 24),
            
            _buildStatsSection(),
            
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
    return Container(
      height: 600,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade700),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final canvasSize = _canvasSize(_nodePositions);
          
          return InteractiveViewer(
            transformationController: _transformationController,
            minScale: 0.1,
            maxScale: 3.0,
            boundaryMargin: _kBoundary,
            child: Stack(
              children: [
                SizedBox(width: canvasSize.width, height: canvasSize.height),
                
                CustomPaint(
                  size: canvasSize,
                  painter: _ConnectionPainter(
                    hunt: _currentHunt,
                    nodePositions: _nodePositions,
                  ),
                ),
                
                ..._nodePositions.entries.map((entry) {
                  final clue = _currentHunt.clues[entry.key];
                  if (clue == null) return const SizedBox.shrink();
                  
                  return Positioned(
                    left: entry.value.dx,
                    top: entry.value.dy,
                    child: _FlowNode(
                      clue: clue,
                      onTap: () => _openEditor(clue.code),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatsSection() {
    final totalClues = _currentHunt.clues.length;
    final connectedClues = _analysis.connected.length;
    final isolatedClues = _analysis.isolated.length;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Gesamt', totalClues, Colors.blue.shade300),
            _buildStatItem('Verbunden', connectedClues, Colors.green.shade300),
            _buildStatItem('Isoliert', isolatedClues, Colors.orange.shade300),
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
          _buildAnalysisCard(
            'Nicht erreichbare Stationen',
            _analysis.unreachable,
            Icons.block,
            Colors.red.shade400,
          ),
          const SizedBox(height: 8),
        ],
        
        if (_analysis.sinks.isNotEmpty) ...[
          _buildAnalysisCard(
            'Sackgassen (ohne Ausgang)',
            _analysis.sinks,
            Icons.stop_circle_outlined,
            Colors.orange.shade400,
          ),
          const SizedBox(height: 8),
        ],
        
        if (_analysis.sources.isNotEmpty) ...[
          _buildAnalysisCard(
            'Startpunkte (ohne Eingang)',
            _analysis.sources,
            Icons.play_circle_outline,
            Colors.green.shade400,
          ),
          const SizedBox(height: 8),
        ],
        
        if (_analysis.cycles.isNotEmpty) ...[
          _buildCyclesCard(),
        ],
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
            title: Text(
              cycle.join(' → '),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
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
              ..._currentHunt.geofenceTriggers.map((trigger) {
                return ListTile(
                  title: Text('ID: ${trigger.id}'),
                  subtitle: Text(trigger.message),
                  dense: true,
                );
              }),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminGeofenceListScreen(hunt: _currentHunt),
                  ),
                ).then((_) => _refreshHunt()),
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
              ...allItems.map((item) {
                return ListTile(
                  title: Text(item.name),
                  subtitle: Text('ID: ${item.id}'),
                  trailing: _getItemIcon(item),
                  dense: true,
                );
              }),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminItemListScreen(hunt: _currentHunt),
                  ),
                ).then((_) => _refreshHunt()),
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
      case ItemCategory.REGULAR:
        return Icon(Icons.inventory, color: Colors.blue.shade300);
      case ItemCategory.INFO:
        return Icon(Icons.info_outline, color: Colors.green.shade300);
      case ItemCategory.INTERACTIVE:
        return Icon(Icons.construction, color: Colors.orange.shade300);
      default:
        return const Icon(Icons.help_outline, color: Colors.grey);
    }
  }
}

// =======================================================================
// GRAPH ANALYSIS & LAYOUT
// =======================================================================

class _GraphAnalysis {
  final List<String> connected;
  final List<String> isolated;
  final List<String> sources;
  final List<String> sinks;
  final List<String> unreachable;
  final List<List<String>> cycles;

  const _GraphAnalysis({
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

  const _LayoutResult({
    required this.positions,
    required this.analysis,
  });
}

class _HierarchicalLayoutCalculator {
  final Hunt hunt;
  late final Map<String, Clue> _clues;
  late final Map<String, String> _normalizedNames;

  _HierarchicalLayoutCalculator({required this.hunt}) {
    _clues = hunt.clues;
    _normalizedNames = {
      for (var key in _clues.keys) key.toLowerCase(): key
    };
  }

  _LayoutResult calculate() {
    if (_clues.isEmpty) {
      return const _LayoutResult(
        positions: {},
        analysis: _GraphAnalysis(),
      );
    }

    final graph = _buildGraph();
    final analysis = _analyzeGraph(graph);
    final positions = _calculatePositions(graph, analysis);

    return _LayoutResult(
      positions: positions,
      analysis: analysis,
    );
  }

  Map<String, List<String>> _buildGraph() {
    final outgoing = <String, List<String>>{};
    for (final entry in _clues.entries) {
      final fromKey = entry.key;
      final clue = entry.value;
      final targets = <String>[];
      final rawTargets = clue.isDecisionRiddle
          ? clue.decisionNextClueCodes ?? []
          : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);
      for (final target in rawTargets) {
        final normalized = _normalizedNames[target.toLowerCase()];
        if (normalized != null) targets.add(normalized);
      }
      outgoing[fromKey] = targets;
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

    final isolated = allNodes.where((n) => (inDegree[n] ?? 0) == 0 && (outDegree[n] ?? 0) == 0).toList();
    final sources = allNodes.where((n) => (inDegree[n] ?? 0) == 0 && (outDegree[n] ?? 0) > 0).toList();
    final sinks = allNodes.where((n) => (outDegree[n] ?? 0) == 0 && (inDegree[n] ?? 0) > 0).toList();
    
    final startNode = _findStartNode(sources);
    final reachable = <String>{};
    if (startNode != null) {
      _dfsReachable(startNode, graph, reachable);
    }

    final connected = reachable.toList();
    final unreachable = allNodes.difference(reachable).difference(isolated.toSet()).toList();
    final cycles = _findCycles(graph);

    return _GraphAnalysis(
      connected: connected,
      isolated: isolated,
      sources: sources,
      sinks: sinks,
      unreachable: unreachable,
      cycles: cycles,
    );
  }

  String? _findStartNode(List<String> sources) {
    for (final source in sources) {
      if (source.toLowerCase().contains('start')) return source;
    }
    return sources.isNotEmpty ? sources.first : null;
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
      if (!visited.contains(node)) {
        dfs(node, []);
      }
    }
    return cycles;
  }

  Map<String, Offset> _calculatePositions(Map<String, List<String>> graph, _GraphAnalysis analysis) {
    final positions = <String, Offset>{};
    double currentY = 40.0;
    double currentX = 40.0;

    // Haupt-Flow
    if (analysis.connected.isNotEmpty) {
      final startNode = _findStartNode(analysis.sources) ?? analysis.connected.first;
      final mainFlowLayout = _layoutComponent(startNode, graph, {startNode, ...analysis.unreachable});
      _addPositions(positions, mainFlowLayout, currentX, currentY);
      currentY += _getMaxY(mainFlowLayout) + _kSectionSpacing;
    }
    
    // Nicht erreichbare Komponenten
    final remainingUnreachable = Set<String>.from(analysis.unreachable);
    while(remainingUnreachable.isNotEmpty) {
      final start = remainingUnreachable.first;
      final componentLayout = _layoutComponent(start, graph, remainingUnreachable);
      _addPositions(positions, componentLayout, currentX, currentY);
      currentY += _getMaxY(componentLayout) + _kSectionSpacing;
      remainingUnreachable.removeAll(componentLayout.keys);
    }

    // Isolierte Knoten
    if (analysis.isolated.isNotEmpty) {
      final isolatedLayout = _layoutGrid(analysis.isolated, currentX, currentY);
      positions.addAll(isolatedLayout);
    }

    return positions;
  }

  Map<String, Offset> _layoutComponent(String startNode, Map<String, List<String>> graph, Set<String> nodesToIgnore) {
    final positions = <String, Offset>{};
    final visited = <String>{};
    _recursiveLayout(startNode, 0, 0, positions, visited, graph, nodesToIgnore);
    return positions;
  }

  double _recursiveLayout(String node, double x, double y, Map<String, Offset> positions, Set<String> visited, Map<String, List<String>> graph, Set<String> nodesToIgnore) {
    if (visited.contains(node)) return 0;
    visited.add(node);

    final children = (graph[node] ?? []).where((child) => !nodesToIgnore.contains(child)).toList();
    double width = 0;

    if (children.isEmpty) {
      positions[node] = Offset(x, y);
      return _kNodeWidth;
    }

    for (final child in children) {
      final childWidth = _recursiveLayout(child, x + width, y + _kNodeHeight + _kVerticalSpacing, positions, visited, graph, nodesToIgnore);
      width += childWidth + _kHorizontalSpacing;
    }
    width -= _kHorizontalSpacing;

    final selfX = x + width / 2 - _kNodeWidth / 2;
    positions[node] = Offset(selfX, y);

    return max(_kNodeWidth, width);
  }

  Map<String, Offset> _layoutGrid(List<String> nodes, double startX, double startY) {
    final positions = <String, Offset>{};
    const nodesPerRow = 5;
    final sortedNodes = List<String>.from(nodes)..sort();
    for (int i = 0; i < sortedNodes.length; i++) {
      final row = i ~/ nodesPerRow;
      final col = i % nodesPerRow;
      final x = startX + col * (_kNodeWidth + _kHorizontalSpacing);
      final y = startY + row * (_kNodeHeight + _kVerticalSpacing);
      positions[sortedNodes[i]] = Offset(x, y);
    }
    return positions;
  }

  void _addPositions(Map<String, Offset> target, Map<String, Offset> source, double offsetX, double offsetY) {
    source.forEach((key, offset) {
      target[key] = Offset(offset.dx + offsetX, offset.dy + offsetY);
    });
  }

  double _getMaxY(Map<String, Offset> positions) {
    if (positions.isEmpty) return 0;
    return positions.values.map((offset) => offset.dy).reduce(max) + _kNodeHeight;
  }
}

// Node Widget
class _FlowNode extends StatelessWidget {
  final Clue clue;
  final VoidCallback onTap;
  const _FlowNode({required this.clue, required this.onTap});

  Color _color() {
    if (clue.code.toLowerCase().contains('start')) return Colors.green.shade800;
    if (clue.isFinalClue) return Colors.amber.shade800;
    if (clue.isDecisionRiddle) return Colors.teal.shade800;
    return Colors.grey.shade800;
  }

  IconData _icon() {
    if (clue.isFinalClue) return Icons.emoji_events_outlined;
    if (clue.isDecisionRiddle) return Icons.alt_route;
    if (clue.isGpsRiddle) return Icons.location_on_outlined;
    if (clue.isRiddle) return Icons.extension_outlined;
    switch (clue.type) {
      case 'image':
        return Icons.image_outlined;
      case 'audio':
        return Icons.audiotrack_outlined;
      case 'video':
        return Icons.movie_outlined;
      default:
        return Icons.description_outlined;
    }
  }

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
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_icon(), color: Colors.white, size: 22),
                const SizedBox(height: 4),
                Text(
                  clue.name ?? clue.code,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Connection Painter
class _ConnectionPainter extends CustomPainter {
  final Hunt hunt;
  final Map<String, Offset> nodePositions;
  final Map<String, String> _normalizedNames;

  _ConnectionPainter({required this.hunt, required this.nodePositions})
      : _normalizedNames = {
          for (var key in hunt.clues.keys) key.toLowerCase(): key
        };

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final arrowPaint = Paint()
      ..color = Colors.grey.shade600
      ..style = PaintingStyle.fill;

    for (final entry in hunt.clues.entries) {
      final clue = entry.value;
      final startPos = nodePositions[clue.code];
      if (startPos == null) continue;

      final targets = <String>[];
      final rawTargets = clue.isDecisionRiddle
          ? clue.decisionNextClueCodes ?? []
          : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);
      
      for (final target in rawTargets) {
        final normalized = _normalizedNames[target.toLowerCase()];
        if (normalized != null) targets.add(normalized);
      }

      for (final target in targets) {
        final endPos = nodePositions[target];
        if (endPos == null) continue;

        final p1 = Offset(startPos.dx + _kNodeWidth / 2, startPos.dy + _kNodeHeight);
        final p2 = Offset(endPos.dx + _kNodeWidth / 2, endPos.dy);
        
        canvas.drawLine(p1, p2, paint);

        // Arrow head
        final dX = p2.dx - p1.dx;
        final dY = p2.dy - p1.dy;
        final angle = atan2(dY, dX);
        const arrowSize = 8.0;
        
        final path = Path();
        path.moveTo(p2.dx - arrowSize * cos(angle - pi / 6), p2.dy - arrowSize * sin(angle - pi / 6));
        path.lineTo(p2.dx, p2.dy);
        path.lineTo(p2.dx - arrowSize * cos(angle + pi / 6), p2.dy - arrowSize * sin(angle + pi / 6));
        path.close();
        canvas.drawPath(path, arrowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
