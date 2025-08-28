import 'package:flutter/material.dart';

class TimeTriggerWidget extends StatefulWidget {
  final String imagePath;

  const TimeTriggerWidget({super.key, required this.imagePath});

  @override
  State<TimeTriggerWidget> createState() => _TimeTriggerWidgetState();
}

class _TimeTriggerWidgetState extends State<TimeTriggerWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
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
        return ColorFiltered(
          colorFilter: ColorFilter.matrix([
            1, 0, 0, 0, 0,
            0, 1, 0, 0, 0,
            0, 0, 1, 0, 0,
            0, 0, 0, _animation.value, 0,
          ]),
          child: Image.asset(widget.imagePath),
        );
      },
    );
  }
}
