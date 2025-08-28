import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class MosaicWidget extends StatefulWidget {
  final String imagePath;

  const MosaicWidget({super.key, required this.imagePath});

  @override
  State<MosaicWidget> createState() => _MosaicWidgetState();
}

class _MosaicWidgetState extends State<MosaicWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    // Animate from a large pixel size (e.g., 50x50) down to 1x1 (clear)
    _animation = Tween<double>(begin: 50.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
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
        ? Image.file(File(widget.imagePath.replaceFirst('file://', '')))
        : Image.asset(widget.imagePath);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // A value of 1.0 or less means no pixelation.
        if (_animation.value <= 1.0) {
          return child!;
        }

        final downscaleMatrix = Matrix4.identity()
          ..scale(1 / _animation.value, 1 / _animation.value);
        final upscaleMatrix = Matrix4.identity()
          ..scale(_animation.value, _animation.value);

        return ClipRect(
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.matrix(
              downscaleMatrix.storage,
              filterQuality: FilterQuality.none,
            ),
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.matrix(
                upscaleMatrix.storage,
                filterQuality: FilterQuality.none,
              ),
              child: child,
            ),
          ),
        );
      },
      child: image,
    );
  }
}
