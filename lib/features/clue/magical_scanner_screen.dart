import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:video_player/video_player.dart';
import '../../../data/models/clue.dart';

enum ScanState { idle, paused, scanning, success, error, timedOut }

class MagicalScannerScreen extends StatefulWidget {
  final Clue clue;
  final VoidCallback onComplete;

  const MagicalScannerScreen({
    super.key,
    required this.clue,
    required this.onComplete,
  });

  @override
  State<MagicalScannerScreen> createState() => _MagicalScannerScreenState();
}

class _MagicalScannerScreenState extends State<MagicalScannerScreen> {
  late VideoPlayerController _videoController;
  StreamSubscription<dynamic>? _sensorSubscription;
  Timer? _scanTimer;
  Timer? _timeoutTimer;
  Timer? _pauseTimer;

  ScanState _scanState = ScanState.idle;
  double _scanProgress = 0.0;
  bool _isMoving = false;
  bool _showIntro = true;

  @override
  void initState() {
    super.initState();
    final introText = widget.clue.magicalScanner?.introText;
    if (introText == null || introText.isEmpty) {
      _showIntro = false;
      _initializeScanner();
    }
  }

  @override
  void dispose() {
    _sensorSubscription?.cancel();
    _scanTimer?.cancel();
    _timeoutTimer?.cancel();
    _pauseTimer?.cancel();
    _videoController.dispose();
    super.dispose();
  }

  void _initializeScanner() {
    const fixedVideoAsset = 'assets/images/magical_scanner.mp4';
    
    _videoController = VideoPlayerController.asset(fixedVideoAsset)
      ..initialize().then((_) {
        if (!mounted) return;
        _videoController.setLooping(true);
        _videoController.setVolume(widget.clue.magicalScanner!.videoVolume);
        setState(() {
          _scanState = ScanState.paused;
        });
        _startSensorListeners();
        _startTimeoutTimer();
      });
  }

  void _startTimeoutTimer() {
    final timeoutSeconds = widget.clue.magicalScanner?.timeoutS;
    if (timeoutSeconds != null && timeoutSeconds > 0) {
      _timeoutTimer = Timer(Duration(seconds: timeoutSeconds), () {
        if (mounted && _scanState != ScanState.success) {
          _sensorSubscription?.cancel();
          _scanTimer?.cancel();
          _videoController.pause();
          setState(() {
            _scanState = ScanState.timedOut;
          });
        }
      });
    }
  }

  void _startSensorListeners() {
    _sensorSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      if (!mounted || _scanState == ScanState.timedOut) return;
      
      final magnitude = sqrt(pow(event.x, 2) + pow(event.y, 2) + pow(event.z, 2));
      final sensitivity = _getMovementThreshold();
      
      final isCurrentlyMoving = magnitude > sensitivity;

      if (isCurrentlyMoving != _isMoving) {
        setState(() {
          _isMoving = isCurrentlyMoving;
          if (_isMoving) {
            _pauseTimer?.cancel();
            if (_scanState == ScanState.paused) {
              _startScan();
            }
          } else {
            _pauseTimer = Timer(const Duration(seconds: 3), () {
              if (_scanState == ScanState.scanning) {
                _pauseScan();
              }
            });
          }
        });
      }
    });
  }

  double _getMovementThreshold() {
    switch (widget.clue.magicalScanner?.movementSensitivity) {
      case 'low':
        return 15.0;
      case 'high':
        return 11.0;
      case 'medium':
      default:
        return 13.0;
    }
  }

  void _startScan() {
    if (!mounted || _scanState == ScanState.scanning || _scanState == ScanState.timedOut) return;
    _videoController.seekTo(Duration.zero);
    setState(() {
      _scanState = ScanState.scanning;
      _videoController.play();
    });

    final scanTimeS = widget.clue.magicalScanner?.scanTimeS ?? 10;
    final totalTicks = scanTimeS * 10; // 10 ticks per second, since timer is 100ms
    final increment = 1.0 / totalTicks;

    _scanTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!_isMoving) {
        // The pause is now handled by the _pauseTimer
        return;
      }
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _scanProgress += increment;
        if (_scanProgress >= 1.0) {
          _scanProgress = 1.0;
          _completeScan();
        }
      });
    });
  }

  void _pauseScan() {
    if (!mounted || _scanState != ScanState.scanning) return;
    _scanTimer?.cancel();
    setState(() {
      _scanState = ScanState.paused;
      _videoController.pause();
    });
  }

  void _completeScan() {
    _scanTimer?.cancel();
    _sensorSubscription?.cancel();
    _timeoutTimer?.cancel();
    _pauseTimer?.cancel();
    setState(() {
      _scanState = ScanState.success;
      _videoController.pause();
    });

    final rewardText = widget.clue.magicalScanner?.rewardText;
    if (rewardText == null || rewardText.isEmpty) {
      Future.delayed(const Duration(milliseconds: 500), () {
        widget.onComplete();
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  void _handleTap() {
    if (_scanState == ScanState.timedOut || _scanState == ScanState.success) return;

    if (widget.clue.magicalScanner?.tapToPause ?? true) {
      if (_scanState == ScanState.scanning) {
        _pauseScan();
      } else if (_scanState == ScanState.paused && _isMoving) {
        _startScan();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showIntro) {
      return _buildIntroView();
    }
    if (_scanState == ScanState.success) {
      final rewardText = widget.clue.magicalScanner?.rewardText;
      if (rewardText != null && rewardText.isNotEmpty) {
        return _buildSuccessView(rewardText);
      }
    }
    return _buildScannerView();
  }

  Widget _buildIntroView() {
    return Scaffold(
      appBar: AppBar(title: const Text('Eingehende Nachricht')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_tethering, size: 80, color: Colors.amber),
            const SizedBox(height: 24),
            Text(
              widget.clue.magicalScanner!.introText!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _showIntro = false;
                });
                _initializeScanner();
              },
              child: const Text('Scanner starten'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessView(String rewardText) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan erfolgreich')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline, size: 80, color: Colors.greenAccent),
            const SizedBox(height: 24),
            Text(
              rewardText,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                widget.onComplete();
                if (mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Weiter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerView() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _handleTap,
        child: Stack(
          children: [
            if (_scanState != ScanState.idle && _videoController.value.isInitialized)
              Center(
                child: AspectRatio(
                  aspectRatio: _videoController.value.aspectRatio,
                  child: VideoPlayer(_videoController),
                ),
              ),
            if (_scanState == ScanState.idle)
              const Center(child: CircularProgressIndicator()),
            if (_scanState == ScanState.error)
              const Center(child: Text('Fehler: Video konnte nicht geladen werden.', style: TextStyle(color: Colors.red))),
            
            // Overlay UI
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getScanStatusText(),
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, backgroundColor: Colors.black54),
                      textAlign: TextAlign.center,
                    ),
                    if (_scanState != ScanState.timedOut)
                      Column(
                        children: [
                          LinearProgressIndicator(
                            value: _scanProgress,
                            backgroundColor: Colors.grey.withOpacity(0.5),
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(_scanProgress * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
             if (_scanState == ScanState.timedOut)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.7),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.timer_off_outlined, color: Colors.red, size: 80),
                        const SizedBox(height: 20),
                        const Text(
                          'Zeit abgelaufen',
                          style: TextStyle(color: Colors.red, fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Schließen'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getScanStatusText() {
    switch (_scanState) {
      case ScanState.scanning:
        return 'SCANNE...';
      case ScanState.paused:
        return _isMoving ? 'Tippen zum Scannen' : 'Bitte bewegen, um den Scan fortzusetzen.';
      case ScanState.success:
        return 'ERFOLGREICH!';
      case ScanState.idle:
        return 'INITIALISIERE...';
      case ScanState.error:
        return 'FEHLER';
      case ScanState.timedOut:
        return 'ZEIT ABGELAUFEN';
    }
  }
}
