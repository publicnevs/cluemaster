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
  String? _errorMessage; // NEU: Für Fehlermeldungen

  static const Map<String, double> _directionToAngle = {
    'Nord': 0, 'Nordost': 45, 'Ost': 90, 'Südost': 135,
    'Süd': 180, 'Südwest': 225, 'West': 270, 'Nordwest': 315,
  };

  @override
  void initState() {
    super.initState();
    _initializeAndStartListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _compassStream?.cancel();
    _soundService.dispose();
    super.dispose();
  }

  // KORRIGIERT: Die Methode prüft jetzt Berechtigungen, bevor sie startet.
  Future<void> _initializeAndStartListeners() async {
    // 1. Berechtigungen prüfen
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Standort-Berechtigung wurde verweigert.';
        });
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Standort-Berechtigung wurde dauerhaft verweigert. Bitte in den App-Einstellungen ändern.';
      });
      return;
    } 

    // 2. Kompass starten
    if (FlutterCompass.events != null) {
      _compassStream = FlutterCompass.events!.listen((CompassEvent event) {
        if (mounted) setState(() => _heading = event.heading);
      });
    }

    // 3. GPS-Stream starten
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 1,
      ),
    ).listen((Position position) {
      if (!mounted) return;

      if (_isLoading) {
        setState(() {
          _stepStartPosition = position;
          _isLoading = false;
          _errorMessage = null;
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
    }, onError: (error) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'GPS-Fehler: ${error.toString()}';
      });
    });
  }

  void _checkStepCompletion() {
    final currentStep = widget.clue.pathSteps[_currentStepIndex];
    if (_distanceTraveled >= currentStep.distance - 2) {
      _soundService.playSound(SoundEffect.success);
      Vibration.vibrate(duration: 200);

      if (_currentStepIndex < widget.clue.pathSteps.length - 1) {
        setState(() {
          _currentStepIndex++;
          _distanceTraveled = 0;
          _isLoading = true; 
        });
      } else {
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
        child: _buildBody(currentStep, targetAngle, progress),
      ),
    );
  }

  // KORRIGIERT: Eigene Methode für den Body, um Fehlerzustände anzuzeigen.
  Widget _buildBody(PathStep currentStep, double targetAngle, double progress) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.redAccent, fontSize: 18),
          ),
        ),
      );
    }

    return Column(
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
        Transform.rotate(
          angle: ((_heading ?? 0) * (pi / 180) * -1),
          child: Image.asset(
            'assets/images/compass_rose.png',
            width: 300,
            height: 300,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
        const Icon(Icons.keyboard_arrow_up_rounded, size: 60, color: Colors.redAccent),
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
