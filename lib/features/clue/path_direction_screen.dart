// lib/features/clue/path_direction_screen.dart

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vibration/vibration.dart';

import '../../core/services/sound_service.dart';
import '../../data/models/clue.dart';

class PathDirectionScreen extends StatefulWidget {
  final Clue clue;
  const PathDirectionScreen({super.key, required this.clue});

  @override
  State<PathDirectionScreen> createState() => _PathDirectionScreenState();
}

class _PathDirectionScreenState extends State<PathDirectionScreen> {
  final SoundService _soundService = SoundService();
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<CompassEvent>? _compassStream;

  int _currentStepIndex = 0;
  Position? _stepStartPosition;
  double _distanceTraveled = 0;
  double? _heading = 0;
  bool _isLoading = true;

  // Map zur Umrechnung der Himmelsrichtungen in Grad
  static const Map<String, double> _directionToAngle = {
    'Nord': 0, 'Nordost': 45, 'Ost': 90, 'Südost': 135,
    'Süd': 180, 'Südwest': 225, 'West': 270, 'Nordwest': 315,
  };

  @override
  void initState() {
    super.initState();
    _startListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _compassStream?.cancel();
    _soundService.dispose();
    super.dispose();
  }

  void _startListeners() async {
    // Startet den Kompass-Listener
    if (FlutterCompass.events != null) {
      _compassStream = FlutterCompass.events!.listen((CompassEvent event) {
        if (mounted) setState(() => _heading = event.heading);
      });
    }

    // Startet den GPS-Listener
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 1, // Update bei jedem Meter
      ),
    ).listen((Position position) {
      if (!mounted) return;

      if (_isLoading) {
        setState(() {
          _stepStartPosition = position;
          _isLoading = false;
        });
      }

      if (_stepStartPosition != null) {
        final distance = Geolocator.distanceBetween(
          _stepStartPosition!.latitude, _stepStartPosition!.longitude,
          position.latitude, position.longitude,
        );
        setState(() => _distanceTraveled = distance);
        _checkStepCompletion();
      }
    });
  }

  void _checkStepCompletion() {
    final currentStep = widget.clue.pathSteps[_currentStepIndex];
    // Kleine Toleranz, damit man nicht exakt treffen muss
    if (_distanceTraveled >= currentStep.distance - 2) {
      _soundService.playSound(SoundEffect.success);
      Vibration.vibrate(duration: 200);

      if (_currentStepIndex < widget.clue.pathSteps.length - 1) {
        // Zum nächsten Schritt wechseln
        setState(() {
          _currentStepIndex++;
          _distanceTraveled = 0;
          _isLoading = true; // Wartet auf die nächste Position für den neuen Startpunkt
        });
      } else {
        // Letzter Schritt erledigt, Rätsel gelöst
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clue.pathSteps.isEmpty) {
      return const Scaffold(body: Center(child: Text("Fehler: Keine Wegbeschreibung gefunden.")));
    }

    final currentStep = widget.clue.pathSteps[_currentStepIndex];
    final targetAngle = _directionToAngle[currentStep.direction] ?? 0;
    final progress = (_distanceTraveled / currentStep.distance).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.clue.name ?? 'Schatzkarte'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade900, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  _buildInstructionCard(currentStep),
                  const Spacer(flex: 1),
                  _buildCompass(targetAngle),
                  const Spacer(flex: 2),
                  _buildDistanceTracker(progress, currentStep.distance),
                  const SizedBox(height: 60),
                ],
              ),
      ),
    );
  }

  Widget _buildInstructionCard(PathStep step) {
    return Card(
      color: Colors.black.withOpacity(0.3),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Text(
          "Schritt ${_currentStepIndex + 1}/${widget.clue.pathSteps.length}:\nGehe ${step.distance} Meter nach ${step.direction}",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, color: Colors.white, height: 1.5),
        ),
      ),
    );
  }

  Widget _buildCompass(double targetAngle) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Kompassrose, die sich mit dem Handy dreht
        Transform.rotate(
          angle: ((_heading ?? 0) * (pi / 180) * -1),
          child: Image.asset(
            'assets/images/compass_rose.png',
            width: 300,
            height: 300,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
        // Fester Pfeil, der immer nach Norden (oben) zeigt
        const Icon(Icons.keyboard_arrow_up_rounded, size: 60, color: Colors.redAccent),
        // Zielpfeil, der sich relativ zum Norden dreht
        Transform.rotate(
          angle: (targetAngle * (pi / 180)),
          child: const Icon(Icons.keyboard_arrow_up_rounded, size: 80, color: Colors.amber),
        ),
      ],
    );
  }

  Widget _buildDistanceTracker(double progress, int totalDistance) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        children: [
          Text(
            '${_distanceTraveled.toStringAsFixed(0)} / $totalDistance Meter',
            style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
          ),
        ],
      ),
    );
  }
}
