// lib/features/shared/widgets/pattern_trace_widget.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class PatternTraceWidget extends StatefulWidget {
  final String correctPattern;
  final Function(bool isCorrect) onPatternSubmitted;

  const PatternTraceWidget({
    super.key,
    required this.correctPattern,
    required this.onPatternSubmitted,
  });

  @override
  State<PatternTraceWidget> createState() => _PatternTraceWidgetState();
}

class _PatternTraceWidgetState extends State<PatternTraceWidget> {
  List<int> _drawnPath = [];
  final GlobalKey _paintKey = GlobalKey();

  void _handlePanStart(DragStartDetails details) {
    // Setzt den Pfad zurück, wenn eine neue Geste beginnt
    if (_drawnPath.isNotEmpty) {
      setState(() {
        _drawnPath = [];
      });
    }
    _updatePath(details.localPosition);
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    _updatePath(details.localPosition);
  }

  void _updatePath(Offset position) {
    final RenderBox? box = _paintKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    final size = box.size;
    final dotRadius = size.width / 12;
    final spacing = size.width / 3;

    for (int i = 0; i < 9; i++) {
      final col = i % 3;
      final row = i ~/ 3;
      final dotCenter = Offset(spacing * (col + 0.5), spacing * (row + 0.5));

      // ===== ÄNDERUNG 1: Größere "Hitbox" für bessere Reaktion =====
      // Der Faktor wurde von 1.5 auf 2.2 erhöht, damit die Punkte leichter getroffen werden.
      if ((position - dotCenter).distance < dotRadius * 2.2) {
        if (!_drawnPath.contains(i + 1)) {
          setState(() {
            _drawnPath.add(i + 1);
          });
        }
        // Kein 'break' hier, damit flüssige Linien über mehrere Punkte möglich sind
      }
    }
  }

  void _checkPattern() {
    final drawnPatternString = _drawnPath.join('-');
    widget.onPatternSubmitted(drawnPatternString == widget.correctPattern);
  }

  void _resetPattern() {
    setState(() {
      _drawnPath = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.0,
          child: Container(
            key: _paintKey,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: GestureDetector(
              onPanDown: (details) {
                _handlePanStart(DragStartDetails(localPosition: details.localPosition));
              },
              onPanStart: _handlePanStart,
              onPanUpdate: _handlePanUpdate,
              onPanEnd: (details) {
                _checkPattern();
              },
              // ===== ÄNDERUNG 2: Scroll-Verhalten beheben =====
              // Diese Zeile sorgt dafür, dass das Widget die "Zieh"-Geste sofort
              // für sich beansprucht und sie nicht an den Scroll-Container weitergibt.
              dragStartBehavior: DragStartBehavior.down,
              child: CustomPaint(
                painter: _PatternPainter(drawnPath: _drawnPath),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "Gezogenes Muster: ${_drawnPath.join(' → ')}",
          style: const TextStyle(fontSize: 16, fontFamily: 'SpecialElite'),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Zurücksetzen'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[700]),
              onPressed: _resetPattern,
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Prüfen'),
              onPressed: _drawnPath.isEmpty ? null : _checkPattern,
            ),
          ],
        )
      ],
    );
  }
}

class _PatternPainter extends CustomPainter {
  final List<int> drawnPath;

  _PatternPainter({required this.drawnPath});

  @override
  void paint(Canvas canvas, Size size) {
    final dotRadius = size.width / 12;
    final spacing = size.width / 3;
    final dotPaint = Paint()..color = Colors.white54;
    final activeDotPaint = Paint()..color = Colors.amber;
    final linePaint = Paint()
      ..color = Colors.amber.withOpacity(0.8) // Leichte Transparenz für die Linie
      ..strokeWidth = 6.0 // Etwas dickere Linie
      ..strokeCap = StrokeCap.round // Abgerundete Enden
      ..style = PaintingStyle.stroke;

    final List<Offset> dotCenters = [];
    for (int i = 0; i < 9; i++) {
      final col = i % 3;
      final row = i ~/ 3;
      final center = Offset(spacing * (col + 0.5), spacing * (row + 0.5));
      dotCenters.add(center);

      final isDotActive = drawnPath.contains(i + 1);
      canvas.drawCircle(center, dotRadius, isDotActive ? activeDotPaint : dotPaint);
    }

    if (drawnPath.length > 1) {
      final path = Path();
      path.moveTo(dotCenters[drawnPath.first - 1].dx, dotCenters[drawnPath.first - 1].dy);
      for (int i = 1; i < drawnPath.length; i++) {
        path.lineTo(dotCenters[drawnPath[i] - 1].dx, dotCenters[drawnPath[i] - 1].dy);
      }
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
