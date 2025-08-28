import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class GlitchImageWidget extends StatefulWidget {
  final String imagePath;

  const GlitchImageWidget({super.key, required this.imagePath});

  @override
  State<GlitchImageWidget> createState() => _GlitchImageWidgetState();
}

class _GlitchImageWidgetState extends State<GlitchImageWidget> {
  late Timer _timer;
  late Future<ui.Image> _imageFuture;
  Uint8List? _imageData;

  @override
  void initState() {
    super.initState();
    _imageFuture = _loadImage();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<ui.Image> _loadImage() async {
    final data = await DefaultAssetBundle.of(context).load(widget.imagePath);
    _imageData = data.buffer.asUint8List();
    final codec = await ui.instantiateImageCodec(_imageData!);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ui.Image>(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return CustomPaint(
            painter: GlitchPainter(snapshot.data!),
            size: Size(snapshot.data!.width.toDouble(), snapshot.data!.height.toDouble()),
          );
        }
        return const CircularProgressIndicator();
      },
    );
  }
}

class GlitchPainter extends CustomPainter {
  final ui.Image image;
  final Random _random = Random();

  GlitchPainter(this.image);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final sliceCount = 30;
    final sliceHeight = size.height / sliceCount;

    for (int i = 0; i < sliceCount; i++) {
      final y = i * sliceHeight;
      final offsetX = (_random.nextDouble() - 0.5) * 20;
      final src = Rect.fromLTWH(0, y, size.width, sliceHeight);
      final dst = Rect.fromLTWH(offsetX, y, size.width, sliceHeight);
      canvas.drawImageRect(image, src, dst, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
