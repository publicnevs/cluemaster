import 'package:flutter/material.dart';
import 'dart:math';

class FragmentationWidget extends StatelessWidget {
  final String imagePath;

  const FragmentationWidget({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: List.generate(4, (index) {
        return ClipPath(
          clipper: _FragmentClipper(index),
          child: Image.asset(imagePath),
        );
      }),
    );
  }
}

class _FragmentClipper extends CustomClipper<Path> {
  final int index;

  _FragmentClipper(this.index);

  @override
  Path getClip(Size size) {
    final path = Path();
    final quadrantWidth = size.width / 2;
    final quadrantHeight = size.height / 2;

    switch (index) {
      case 0:
        path.addRect(Rect.fromLTWH(0, 0, quadrantWidth, quadrantHeight));
        break;
      case 1:
        path.addRect(Rect.fromLTWH(quadrantWidth, 0, quadrantWidth, quadrantHeight));
        break;
      case 2:
        path.addRect(Rect.fromLTWH(0, quadrantHeight, quadrantWidth, quadrantHeight));
        break;
      case 3:
        path.addRect(Rect.fromLTWH(quadrantWidth, quadrantHeight, quadrantWidth, quadrantHeight));
        break;
    }
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
