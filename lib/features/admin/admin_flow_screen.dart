// lib/features/admin/admin_flow_screen.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import '../../data/models/clue.dart';
import 'admin_editor_screen.dart';

// KORREKTUR: Hilfsfunktion, um einen Offset/Vektor zu normalisieren
extension OffsetNormalization on Offset {
  Offset normalized() {
    final d = distance;
    if (d == 0) {
      return Offset.zero;
    }
    return this / d;
  }
}

// Konstanten für das Layout des Graphen
const double _kNodeWidth = 150.0;
const double _kNodeHeight = 70.0;
const double _kHorizontalSpacing = 50.0;
const double _kVerticalSpacing = 80.0;

class AdminFlowScreen extends StatefulWidget {
  final Hunt hunt;
  const AdminFlowScreen({super.key, required this.hunt});

  @override
  State<AdminFlowScreen> createState() => _AdminFlowScreenState();
}

class _AdminFlowScreenState extends State<AdminFlowScreen> {
  late Hunt _currentHunt;
  final ClueService _clueService = ClueService();
  final TransformationController _transformationController = TransformationController();

  // Speichert die berechneten Positionen und Verbindungen
  Map<String, Offset> _nodePositions = {};
  List<Clue> _unlinkedClues = [];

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

  /// Startet die Layout-Berechnung und aktualisiert den State
  void _calculateLayout() {
    final calculator = _FlowLayoutCalculator(hunt: _currentHunt);
    final layout = calculator.calculateLayout();
    setState(() {
      _nodePositions = layout.positions;
      _unlinkedClues = layout.unlinkedClues;
    });
  }

  /// Lädt die Missionsdaten neu und berechnet das Layout neu
  Future<void> _refreshHunt() async {
    final allHunts = await _clueService.loadHunts();
    if (mounted) {
      setState(() {
        _currentHunt = allHunts.firstWhere((h) => h.name == widget.hunt.name,
            orElse: () => _currentHunt);
        _calculateLayout();
      });
    }
  }

  /// Öffnet den Editor und verarbeitet das Ergebnis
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

  /// Zeigt die Vorschau einer Station in einem Bottom Sheet an
  void _showPeekView(Clue clue) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(clue.name ?? clue.code, style: Theme.of(context).textTheme.headlineSmall),
              const Divider(height: 24),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Typ'),
                subtitle: Text('${clue.type}${clue.isRiddle ? " (Rätsel)" : ""}'),
              ),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Nächste Station'),
                subtitle: Text(clue.isFinalClue ? 'Finale Station' : clue.nextClueCode ?? 'Nicht verknüpft'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _openEditor(clue.code);
                },
                icon: const Icon(Icons.edit_note),
                label: const Text('Station bearbeiten'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Flow: ${_currentHunt.name}'),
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
        minScale: 0.1,
        maxScale: 2.0,
        boundaryMargin: const EdgeInsets.all(100.0),
        child: SizedBox(
          width: 3000, // Große Leinwand für freies Panning
          height: 5000,
          child: Stack(
            children: [
              // 1. Verbindungen zeichnen
              CustomPaint(
                size: const Size(3000, 5000),
                painter: _ConnectionPainter(
                  hunt: _currentHunt,
                  nodePositions: _nodePositions,
                ),
              ),
              // 2. Stationen (Knoten) platzieren
              ..._nodePositions.entries.map((entry) {
                final code = entry.key;
                final position = entry.value;
                final clue = _currentHunt.clues[code];
                if (clue == null) return const SizedBox.shrink();

                return Positioned(
                  left: position.dx,
                  top: position.dy,
                  child: _FlowNode(
                    clue: clue,
                    onTap: () => _showPeekView(clue),
                  ),
                );
              }),
              // 3. Unverknüpfte Stationen anzeigen
              Positioned(
                left: 20,
                top: 20,
                child: _UnlinkedItemsBox(
                  clues: _unlinkedClues,
                  onTap: (clue) => _showPeekView(clue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ein Widget, das eine einzelne Station im Flow darstellt
class _FlowNode extends StatelessWidget {
  final Clue clue;
  final VoidCallback onTap;

  const _FlowNode({required this.clue, required this.onTap});

  Color _getNodeColor() {
    if (clue.code.toLowerCase().contains('start')) return Colors.green.shade800;
    if (clue.isFinalClue) return Colors.amber.shade800;
    if (clue.isDecisionRiddle) return Colors.teal.shade800;
    return Colors.grey.shade800;
  }

  IconData _getIconForClueType() {
    if (clue.isFinalClue) return Icons.emoji_events_outlined;
    if (clue.isDecisionRiddle) return Icons.alt_route;
    if (clue.isGpsRiddle) return Icons.location_on_outlined;
    if (clue.isRiddle) return Icons.extension_outlined;
    switch (clue.type) {
      case 'image': return Icons.image_outlined;
      case 'audio': return Icons.audiotrack_outlined;
      case 'video': return Icons.movie_outlined;
      default: return Icons.description_outlined;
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
          color: _getNodeColor(),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_getIconForClueType(), color: Colors.white, size: 24),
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

/// Zeichnet die Verbindungslinien zwischen den Stationen
class _ConnectionPainter extends CustomPainter {
  final Hunt hunt;
  final Map<String, Offset> nodePositions;

  _ConnectionPainter({required this.hunt, required this.nodePositions});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[600]!
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    final arrowPaint = Paint()
      ..color = Colors.grey[600]!
      ..style = PaintingStyle.fill;

    for (final entry in hunt.clues.entries) {
      final clue = entry.value;
      final startPos = nodePositions[clue.code];
      if (startPos == null) continue;

      final List<String> nextCodes = clue.isDecisionRiddle
          ? clue.decisionNextClueCodes ?? []
          : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);

      for (final nextCode in nextCodes) {
        final endPos = nodePositions[nextCode];
        if (endPos == null) continue;
        
        final p1 = Offset(startPos.dx + _kNodeWidth / 2, startPos.dy + _kNodeHeight);
        final p2 = Offset(endPos.dx + _kNodeWidth / 2, endPos.dy);
        
        canvas.drawLine(p1, p2, paint);

        // Pfeilspitze zeichnen
        final direction = (p2 - p1).normalized();
        final arrowPath = Path();
        arrowPath.moveTo(p2.dx, p2.dy);
        arrowPath.lineTo(p2.dx - direction.dx * 10 + direction.dy * 5, p2.dy - direction.dy * 10 - direction.dx * 5);
        arrowPath.lineTo(p2.dx - direction.dx * 10 - direction.dy * 5, p2.dy - direction.dy * 10 + direction.dx * 5);
        arrowPath.close();
        canvas.drawPath(arrowPath, arrowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Eine Box, die die unverknüpften Stationen anzeigt
class _UnlinkedItemsBox extends StatelessWidget {
  final List<Clue> clues;
  final Function(Clue) onTap;

  const _UnlinkedItemsBox({required this.clues, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (clues.isEmpty) return const SizedBox.shrink();

    return Container(
      width: _kNodeWidth + 40,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24, style: BorderStyle.solid, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(Icons.link_off, size: 16),
              SizedBox(width: 8),
              Text("Unverknüpft"),
            ],
          ),
          const Divider(height: 16),
          ...clues.map((clue) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: _FlowNode(clue: clue, onTap: () => onTap(clue)),
          )),
        ],
      ),
    );
  }
}

/// Enthält die komplexe Logik zur Berechnung der Knotenpositionen
class _FlowLayoutCalculator {
  final Hunt hunt;
  final Map<String, Clue> _clues;
  final Map<String, String> _normalizedClueKeys;

  _FlowLayoutCalculator({required this.hunt})
      : _clues = hunt.clues,
        _normalizedClueKeys = {for (var k in hunt.clues.keys) k.toLowerCase(): k};

  _LayoutResult calculateLayout() {
    final positions = <String, Offset>{};
    final visited = <String>{};
    final allClueCodes = _clues.keys.toSet();

    final startCode = _findStartCode();

    if (startCode != null) {
      _calculatePositions(startCode, 0, 0, positions, visited);
    }

    final unlinkedClues = allClueCodes
        .difference(visited)
        .map((code) => _clues[code]!)
        .toList();

    return _LayoutResult(positions: positions, unlinkedClues: unlinkedClues);
  }

  String? _findStartCode() {
    final lowerCaseKeys = _clues.keys.map((k) => k.toLowerCase()).toList();
    int startIndex = lowerCaseKeys.indexOf('start');
    if (startIndex != -1) {
      return _clues.keys.toList()[startIndex];
    }
    return _clues.isNotEmpty ? _clues.keys.first : null;
  }

  /// Rekursive Funktion zur Positionierung der Knoten
  void _calculatePositions(String code, double x, double y,
      Map<String, Offset> positions, Set<String> visited) {
    if (visited.contains(code)) return;

    final originalKey = _normalizedClueKeys[code.toLowerCase()];
    if (originalKey == null) return;
    
    final clue = _clues[originalKey]!;
    visited.add(originalKey);
    positions[originalKey] = Offset(1500 + x, 100 + y); // Start in der Mitte der Leinwand

    final nextCodes = clue.isDecisionRiddle
        ? clue.decisionNextClueCodes ?? []
        : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);

    if (nextCodes.isEmpty) return;

    final totalWidth = (nextCodes.length - 1) * (_kNodeWidth + _kHorizontalSpacing);
    double startX = x - totalWidth / 2;

    for (final nextCode in nextCodes) {
      _calculatePositions(
          nextCode, startX, y + _kNodeHeight + _kVerticalSpacing, positions, visited);
      startX += _kNodeWidth + _kHorizontalSpacing;
    }
  }
}

/// Ein Hilfsobjekt, das das Ergebnis der Layout-Berechnung enthält
class _LayoutResult {
  final Map<String, Offset> positions;
  final List<Clue> unlinkedClues;
  _LayoutResult({required this.positions, required this.unlinkedClues});
}
