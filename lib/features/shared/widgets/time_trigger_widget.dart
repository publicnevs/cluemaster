import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';

class TimeTriggerWidget extends StatefulWidget {
  final String imagePath;
  final int stationProgress;

  const TimeTriggerWidget({super.key, required this.imagePath, required this.stationProgress});

  @override
  State<TimeTriggerWidget> createState() => _TimeTriggerWidgetState();
}

class _TimeTriggerWidgetState extends State<TimeTriggerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Calculate duration based on station progress
    // The formula is: 20s - (progress - 2) * 2s
    // Clamped between 4s and 20s.
    final int durationInSeconds = (20 - (widget.stationProgress - 2) * 2).clamp(4, 20);

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: durationInSeconds),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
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
        ? Image.file(File(widget.imagePath.replaceFirst('file://', '')), fit: BoxFit.cover)
        : Image.asset(widget.imagePath, fit: BoxFit.cover);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12.0),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: FittedBox(
          fit: BoxFit.contain,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              final sat = _animation.value;
              final unsat = 1 - sat;

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Image with saturation animation
                  ColorFiltered(
                    colorFilter: ColorFilter.matrix([
                      0.2126 + 0.7874 * sat, 0.7152 * unsat, 0.0722 * unsat, 0, 0,
                      0.2126 * unsat, 0.7152 + 0.2848 * sat, 0.0722 * unsat, 0, 0,
                      0.2126 * unsat, 0.7152 * unsat, 0.0722 + 0.9278 * sat, 0, 0,
                      0, 0, 0, 1, 0,
                    ]),
                    child: child,
                  ),
                  // Brown overlay with opacity animation
                  Opacity(
                    opacity: 1 - _animation.value,
                    child: Container(
                      color: const Color(0xFF6d4c41), // A darker, more typical brown
                    ),
                  ),
                ],
              );
            },
            child: image,
          ),
        ),
      ),
    );
  }
}
