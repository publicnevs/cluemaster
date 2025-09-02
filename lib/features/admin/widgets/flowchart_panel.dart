import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';
import '../state/desktop_editor_provider.dart';

// Konstanten für das Layout des Graphen
const double _kNodeWidth = 140.0;
const double _kNodeHeight = 60.0;
const double _kGridSpacingX = 180.0;
const double _kGridSpacingY = 80.0;
const double _kPadding = 40.0;

class FlowchartPanel extends StatefulWidget {
  final Hunt? hunt;

  const FlowchartPanel({super.key, this.hunt});

  @override
  State<FlowchartPanel> createState() => _FlowchartPanelState();
}

class _FlowchartPanelState extends State<FlowchartPanel> {
  final TransformationController _transformationController = TransformationController();
  Map<String, Offset> _nodePositions = {};

  @override
  void initState() {
    super.initState();
    if (widget.hunt != null) {
      _calculateLayout(widget.hunt!);
    }
  }

  @override
  void didUpdateWidget(covariant FlowchartPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hunt?.name != oldWidget.hunt?.name || widget.hunt?.clues.length != oldWidget.hunt?.clues.length) {
      if (widget.hunt != null) {
        _calculateLayout(widget.hunt!);
      }
    }
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _calculateLayout(Hunt hunt) {
    // Diese Logik erstellt ein einfaches Gitter-Layout für die Stationen.
    final positions = <String, Offset>{};
    final nodes = hunt.clues.keys.toList();
    const nodesPerRow = 2; // Weniger Knoten pro Reihe für eine vertikalere Ansicht

    for (int i = 0; i < nodes.length; i++) {
      final row = i ~/ nodesPerRow;
      final col = i % nodesPerRow;
      positions[nodes[i]] = Offset(
        col * _kGridSpacingX,
        row * _kGridSpacingY,
      );
    }
    
    setState(() {
      _nodePositions = positions;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _fitToContent());
  }

  void _fitToContent() {
      final viewport = context.size;
      if (_nodePositions.isEmpty || viewport == null || viewport.isEmpty) return;

      double minX = double.infinity, minY = double.infinity;
      double maxX = -double.infinity, maxY = -double.infinity;

      _nodePositions.forEach((_, offset) {
          minX = min(minX, offset.dx);
          minY = min(minY, offset.dy);
          maxX = max(maxX, offset.dx + _kNodeWidth);
          maxY = max(maxY, offset.dy + _kNodeHeight);
      });

      final contentBounds = Rect.fromLTRB(minX - _kPadding, minY - _kPadding, maxX + _kPadding, maxY + _kPadding);
      
      final scaleX = viewport.width / contentBounds.width;
      final scaleY = viewport.height / contentBounds.height;
      final scale = min(scaleX, scaleY) * 0.9;

      final scaledContentWidth = contentBounds.width * scale;
      final scaledContentHeight = contentBounds.height * scale;

      final translateX = (viewport.width - scaledContentWidth) / 2 - contentBounds.left * scale;
      final translateY = (viewport.height - scaledContentHeight) / 2 - contentBounds.top * scale;

      _transformationController.value = Matrix4.identity()
        ..translate(translateX, translateY)
        ..scale(scale, scale, scale);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hunt == null || _nodePositions.isEmpty) {
      return const Center(child: Text("Keine Mission ausgewählt"));
    }

    final contentBounds = _getContentBounds();

    return InteractiveViewer(
      transformationController: _transformationController,
      minScale: 0.1,
      maxScale: 2.0,
      constrained: false,
      child: SizedBox(
        width: contentBounds.width,
        height: contentBounds.height,
        child: Stack(
          children: [
            CustomPaint(
              size: Size(contentBounds.width, contentBounds.height),
              painter: _ConnectionPainter(
                hunt: widget.hunt!,
                nodePositions: _nodePositions,
                contentBounds: contentBounds,
              ),
            ),
            ..._nodePositions.entries.map((entry) {
              final clue = widget.hunt!.clues[entry.key];
              if (clue == null) return const SizedBox.shrink();

              return Positioned(
                left: entry.value.dx - contentBounds.left,
                top: entry.value.dy - contentBounds.top,
                child: _FlowNode(
                  clue: clue,
                  onTap: () {
                    context.read<DesktopEditorProvider>().selectClue(clue);
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Rect _getContentBounds() {
    if (_nodePositions.isEmpty) return Rect.zero;
    double minX = double.infinity, minY = double.infinity;
    double maxX = -double.infinity, maxY = -double.infinity;
    _nodePositions.forEach((_, offset) {
      minX = min(minX, offset.dx);
      minY = min(minY, offset.dy);
      maxX = max(maxX, offset.dx + _kNodeWidth);
      maxY = max(maxY, offset.dy + _kNodeHeight);
    });
    return Rect.fromLTRB(minX - _kPadding, minY - _kPadding, maxX + _kPadding, maxY + _kPadding);
  }
}

class _FlowNode extends StatelessWidget {
  final Clue clue;
  final VoidCallback onTap;

  const _FlowNode({required this.clue, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color nodeColor = Colors.grey.shade700;
    if (clue.code.toLowerCase().contains('start')) nodeColor = Colors.green.shade700;
    if (clue.isFinalClue) nodeColor = Colors.amber.shade700;
    if (clue.isDecisionRiddle) nodeColor = Colors.purple.shade700;

    return SizedBox(
      width: _kNodeWidth,
      height: _kNodeHeight,
      child: Material(
        color: nodeColor,
        elevation: 2,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: Text(
                clue.name?.isNotEmpty == true ? clue.name! : clue.code,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConnectionPainter extends CustomPainter {
  final Hunt hunt;
  final Map<String, Offset> nodePositions;
  final Rect contentBounds;

  _ConnectionPainter({required this.hunt, required this.nodePositions, required this.contentBounds});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade500
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    final arrowPaint = Paint()
      ..color = Colors.grey.shade500
      ..style = PaintingStyle.fill;

    for (final clue in hunt.clues.values) {
      final startPos = nodePositions[clue.code];
      if (startPos == null) continue;

      final targets = clue.isDecisionRiddle
          ? clue.decisionNextClueCodes ?? []
          : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);

      for (final targetCode in targets) {
        final endPos = nodePositions[targetCode];
        if (endPos == null) continue;

        final startCenter = Offset(startPos.dx - contentBounds.left + _kNodeWidth / 2, startPos.dy - contentBounds.top + _kNodeHeight / 2);
        final endCenter = Offset(endPos.dx - contentBounds.left + _kNodeWidth / 2, endPos.dy - contentBounds.top + _kNodeHeight / 2);
        
        canvas.drawLine(startCenter, endCenter, paint);
        _drawArrowHead(canvas, startCenter, endCenter, arrowPaint);
      }
    }
  }

  void _drawArrowHead(Canvas canvas, Offset start, Offset end, Paint paint) {
    final direction = atan2(end.dy - start.dy, end.dx - start.dx);
    const arrowSize = 8.0;
    const arrowAngle = pi / 6;
    
    final path = Path()
      ..moveTo(end.dx - arrowSize * cos(direction - arrowAngle), end.dy - arrowSize * sin(direction - arrowAngle))
      ..lineTo(end.dx, end.dy)
      ..lineTo(end.dx - arrowSize * cos(direction + arrowAngle), end.dy - arrowSize * sin(direction + arrowAngle));
      
    canvas.drawPath(path, paint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
