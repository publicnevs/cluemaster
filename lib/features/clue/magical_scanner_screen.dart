import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:clue_master/data/models/clue.dart';

class MagicalScannerScreen extends StatefulWidget {
  final Clue clue;

  const MagicalScannerScreen({super.key, required this.clue});

  @override
  State<MagicalScannerScreen> createState() => _MagicalScannerScreenState();
}

class _MagicalScannerScreenState extends State<MagicalScannerScreen> {
  late VideoPlayerController _videoController;
  late StreamSubscription<GyroscopeEvent> _gyroscopeSubscription;
  late StreamSubscription<AccelerometerEvent> _accelerometerSubscription;

  double _progress = 0.0;
  bool _isMoving = false;
  Timer? _stillnessTimer;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset(widget.clue.magicalScanner!.videoAsset)
      ..initialize().then((_) {
        _videoController.setLooping(true);
        _videoController.play();
        setState(() {});
      });

    _accelerometerSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      _handleMovement(event.x.abs() + event.y.abs() + event.z.abs());
    });

    _gyroscopeSubscription = gyroscopeEvents.listen((GyroscopeEvent event) {
      _handleMovement(event.x.abs() + event.y.abs() + event.z.abs());
    });
  }

  void _handleMovement(double magnitude) {
    final sensitivity = widget.clue.magicalScanner!.movementSensitivity == 'low' ? 0.5 : (widget.clue.magicalScanner!.movementSensitivity == 'medium' ? 1.0 : 2.0);
    if (magnitude > sensitivity) {
      _stillnessTimer?.cancel();
      setState(() {
        _isMoving = true;
        _progress += 0.01;
      });
      if (_progress >= 1.0) {
        // Scan complete
      }
    } else {
      _stillnessTimer ??= Timer(const Duration(milliseconds: 1500), () {
        setState(() {
          _isMoving = false;
        });
      });
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _accelerometerSubscription.cancel();
    _gyroscopeSubscription.cancel();
    _stillnessTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _videoController.value.size.width,
                height: _videoController.value.size.height,
                child: VideoPlayer(_videoController),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isMoving ? 'Scannen...' : 'Scan pausiert',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                CircularProgressIndicator(
                  value: _progress,
                  backgroundColor: Colors.white.withOpacity(0.5),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
