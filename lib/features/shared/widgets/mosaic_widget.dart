import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class MosaicWidget extends StatefulWidget {
  final String imagePath;

  const MosaicWidget({super.key, required this.imagePath});

  @override
  State<MosaicWidget> createState() => _MosaicWidgetState();
}

class _MosaicWidgetState extends State<MosaicWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _animation = Tween<double>(begin: 20, end: 0).animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: _animation.value, sigmaY: _animation.value),
          child: Image.asset(widget.imagePath),
        );
      },
    );
  }
}
