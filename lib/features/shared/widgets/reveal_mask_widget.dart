import 'dart:async';
import 'package:flutter/material.dart';

class RevealMaskWidget extends StatefulWidget {
  final String imagePath;

  const RevealMaskWidget({super.key, required this.imagePath});

  @override
  State<RevealMaskWidget> createState() => _RevealMaskWidgetState();
}

class _RevealMaskWidgetState extends State<RevealMaskWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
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
        return ShaderMask(
          shaderCallback: (rect) {
            return RadialGradient(
              radius: _animation.value * 2,
              colors: const [Colors.transparent, Colors.black],
              stops: const [0.5, 1.0],
            ).createShader(rect);
          },
          blendMode: BlendMode.dstIn,
          child: Image.asset(widget.imagePath),
        );
      },
    );
  }
}
