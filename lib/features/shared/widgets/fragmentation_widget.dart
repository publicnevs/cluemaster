import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';

class FragmentationWidget extends StatefulWidget {
  final String imagePath;

  const FragmentationWidget({super.key, required this.imagePath});

  @override
  State<FragmentationWidget> createState() => _FragmentationWidgetState();
}

class _FragmentationWidgetState extends State<FragmentationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<Offset>> _animations;
  final int _gridSize = 4;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _animations = List.generate(_gridSize * _gridSize, (index) {
      final random = Random();
      final dx = (random.nextDouble() - 0.5) * 2.0;
      final dy = (random.nextDouble() - 0.5) * 2.0;
      return Tween<Offset>(
        begin: Offset(dx, dy),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      );
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.imagePath.startsWith('file://')
        ? Image.file(File(widget.imagePath.replaceFirst('file://', '')), fit: BoxFit.cover)
        : Image.asset(widget.imagePath, fit: BoxFit.cover);

    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _gridSize,
            ),
            itemCount: _gridSize * _gridSize,
            itemBuilder: (context, index) {
              int row = index ~/ _gridSize;
              int col = index % _gridSize;

              return FractionalTranslation(
                translation: _animations[index].value,
                child: ClipPath(
                  clipper: _FragmentClipper(
                    row: row,
                    col: col,
                    gridSize: _gridSize,
                  ),
                  child: image,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _FragmentClipper extends CustomClipper<Path> {
  final int row;
  final int col;
  final int gridSize;

  _FragmentClipper({required this.row, required this.col, required this.gridSize});

  @override
  Path getClip(Size size) {
    final path = Path();
    final double pieceWidth = size.width / gridSize;
    final double pieceHeight = size.height / gridSize;
    final double x = col * pieceWidth;
    final double y = row * pieceHeight;

    // Create a path for a single grid cell
    path.addRect(Rect.fromLTWH(x, y, pieceWidth, pieceHeight));
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
