import 'dart:io';
import 'package:flutter/material.dart';

class RevealMaskWidget extends StatefulWidget {
  final String imagePath;

  const RevealMaskWidget({super.key, required this.imagePath});

  @override
  State<RevealMaskWidget> createState() => _RevealMaskWidgetState();
}

class _RevealMaskWidgetState extends State<RevealMaskWidget> {
  final List<Offset> _points = [];

  @override
  Widget build(BuildContext context) {
    final image = widget.imagePath.startsWith('file://')
        ? Image.file(File(widget.imagePath.replaceFirst('file://', '')), fit: BoxFit.cover)
        : Image.asset(widget.imagePath, fit: BoxFit.cover);

    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _points.add(details.localPosition);
        });
      },
      onPanEnd: (details) {
        // Optional: clear points after a delay
        // Future.delayed(const Duration(seconds: 2), () {
        //   setState(() => _points.clear());
        // });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          image,
          ClipPath(
            clipper: _FogClipper(points: _points),
            child: Container(
              color: Colors.black.withOpacity(0.85),
            ),
          ),
          Center(
            child: Text(
              'Wische, um den Nebel zu entfernen',
              style: TextStyle(
                color: _points.isEmpty ? Colors.white : Colors.transparent,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FogClipper extends CustomClipper<Path> {
  final List<Offset> points;

  _FogClipper({required this.points});

  @override
  Path getClip(Size size) {
    final path = Path();
    path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    for (final point in points) {
      path.addOval(Rect.fromCircle(center: point, radius: 40.0));
    }
    path.fillType = PathFillType.evenOdd;
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}