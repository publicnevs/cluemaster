import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:clue_master/data/models/clue.dart';

enum ScanState { idle, scanning, paused, completed }

class MagicalScannerScreen extends StatefulWidget {
  final Clue clue;
  final VoidCallback onComplete;

  const MagicalScannerScreen({super.key, required this.clue, required this.onComplete});

  @override
  State<MagicalScannerScreen> createState() => _MagicalScannerScreenState();
}

class _MagicalScannerScreenState extends State<MagicalScannerScreen> {
  late VideoPlayerController _videoController;
  StreamSubscription? _sensorSubscription;
  Timer? _stillnessTimer;
  Timer? _progressTimer;

  ScanState _scanState = ScanState.idle;
  double _progress = 0.0;
  String _statusText = "Bewege dein Gerät, um den Scan zu starten.";

  @override
  void initState() {
    super.initState();
    _initializeScanner();
  }

  void _initializeScanner() {
    // Das Video-Asset wird hier direkt im Code festgelegt und ist nicht mehr von der Clue-Konfiguration abhängig.
    const fixedVideoAsset = 'assets/images/magical_scanner.mp4';
    
    _videoController = VideoPlayerController.asset(fixedVideoAsset)
      ..initialize().then((_) {
        _videoController.setLooping(true);
        _videoController.setVolume(widget.clue.magicalScanner!.videoVolume);
        setState(() {
          _scanState = ScanState.paused;
        });
      });
    _startSensorListeners();
  }

  void _startSensorListeners() {
    double sensitivity = 1.5; // Default medium
    if (widget.clue.magicalScanner!.movementSensitivity == 'low') sensitivity = 0.8;
    if (widget.clue.magicalScanner!.movementSensitivity == 'high') sensitivity = 2.5;

    _sensorSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      final magnitude = event.x.abs() + event.y.abs() + event.z.abs();
      if (magnitude > sensitivity) {
        _handleMovement();
      }
    });
  }

  void _handleMovement() {
    _stillnessTimer?.cancel();
    if (_scanState == ScanState.paused) {
      _startScanning();
    }
    _stillnessTimer = Timer(const Duration(milliseconds: 1500), _pauseScanning);
  }

  void _startScanning() {
    if (_scanState == ScanState.completed) return;
    _videoController.play();
    setState(() {
      _scanState = ScanState.scanning;
      _statusText = "Scannen... halte die Bewegung aufrecht.";
    });
    _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_scanState == ScanState.scanning) {
        setState(() {
          _progress += 1 / (widget.clue.magicalScanner!.scanTimeS * 10);
          if (_progress >= 1.0) {
            _completeScan();
          }
        });
      }
    });
  }

  void _pauseScanning() {
    if (_scanState == ScanState.completed) return;
    _videoController.pause();
    _progressTimer?.cancel();
    setState(() {
      _scanState = ScanState.paused;
      _statusText = "Scan pausiert – bewege dein Gerät, um fortzufahren.";
    });
  }

  void _completeScan() {
    _progress = 1.0;
    _progressTimer?.cancel();
    _stillnessTimer?.cancel();
    _sensorSubscription?.cancel();
    _videoController.pause();
    setState(() {
      _scanState = ScanState.completed;
      _statusText = "Gut gemacht! Der Scanner hat das Verborgene freigelegt.";
    });
  }

  void _toggleManualPause() {
    if (widget.clue.magicalScanner!.tapToPause) {
      if (_scanState == ScanState.scanning) {
        _pauseScanning();
      } else if (_scanState == ScanState.paused) {
        _startScanning();
      }
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _sensorSubscription?.cancel();
    _stillnessTimer?.cancel();
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _toggleManualPause,
        child: Stack(
          children: [
            if (_videoController.value.isInitialized)
              SizedBox.expand(
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _videoController.value.size.width,
                      height: _videoController.value.size.height,
                      child: VideoPlayer(_videoController),
                    ),
                  ),
                ),
              ),
            if (_scanState == ScanState.completed)
              _buildRewardOverlay()
            else
              _buildScanningUI(),
          ],
        ),
      ),
    );
  }

  Widget _buildScanningUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _statusText,
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 8)]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: 150,
            height: 150,
            child: CircularProgressIndicator(
              value: _progress,
              strokeWidth: 10,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _statusText,
              style: const TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Hier wird die Belohnung (Bild/Text) angezeigt
            Text(
              widget.clue.rewardText ?? "Belohnung freigeschaltet!",
              style: const TextStyle(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                widget.onComplete();
                Navigator.of(context).pop();
              },
              child: const Text('Weiter'),
            ),
          ],
        ),
      ),
    );
  }
}
