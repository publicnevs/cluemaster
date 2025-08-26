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
  String? _errorMessage;

  // NEUE VARIABLEN
  double? _bearingFromStart; // Speichert den Peilwinkel vom Startpunkt
  static const double _directionTolerance = 22.5; // Toleranz in Grad (±22.5°)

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

  Future<void> _initializeAndStartListeners() async {
    setState(() => _isLoading = true);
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
    distanceFilter: 1, // Auf 1 Meter setzen für genauere Updates
  ),
).listen((Position position) {
  if (!mounted) return;

  if (_isLoading || _stepStartPosition == null) {
    setState(() {
      _stepStartPosition = position;
      _isLoading = false;
      _errorMessage = null;
    });
    return; // Warten auf die nächste Positionsänderung für die Berechnung
  }

  // Peilwinkel von Start zu aktueller Position berechnen
  final currentBearing = Geolocator.bearingBetween(
    _stepStartPosition!.latitude,
    _stepStartPosition!.longitude,
    position.latitude,
    position.longitude,
  );

  final currentStep = widget.clue.pathSteps[_currentStepIndex];
  final targetAngle = _directionToAngle[currentStep.direction] ?? 0;

  // Differenz zwischen Soll-Richtung und Bewegungsrichtung berechnen
  double angleDifference = (targetAngle - currentBearing).abs();
  if (angleDifference > 180) {
    angleDifference = 360 - angleDifference; // Korrigiert den "Überlauf" bei 360°
  }

  // Distanz NUR DANN ZÄHLEN, wenn die Richtung stimmt
  if (angleDifference <= _directionTolerance) {
    final distance = Geolocator.distanceBetween(
      _stepStartPosition!.latitude,
      _stepStartPosition!.longitude,
      position.latitude,
      position.longitude,
    );
    setState(() {
      _distanceTraveled = distance;
      _bearingFromStart = currentBearing;
    });
    _checkStepCompletion();
  } else {
    // Optional: Dem Nutzer anzeigen, dass er in die falsche Richtung geht
    setState(() {
       _bearingFromStart = currentBearing;
    });
  }
}, onError: (error) {
  if(mounted) {
    setState(() {
      _isLoading = false;
      _errorMessage = 'GPS-Fehler: ${error.toString()}';
    });
  }
});
  }

  void _checkStepCompletion() {
    if (_currentStepIndex >= widget.clue.pathSteps.length) return;

    final currentStep = widget.clue.pathSteps[_currentStepIndex];
    if (_distanceTraveled >= currentStep.distance) { // Trigger when distance is met or exceeded
      _soundService.playSound(SoundEffect.success);
      Vibration.vibrate(duration: 200);

      if (_currentStepIndex < widget.clue.pathSteps.length - 1) {
        // Move to the next step
        setState(() {
          _currentStepIndex++;
          _distanceTraveled = 0;
          _stepStartPosition = null; // Reset start position for the new step
          _isLoading = true; 
        });
      } else {
        // Last step completed
        Navigator.pop(context, true);
      }
    }
  }

  void _resetStep() async {
    try {
      // Holt die aktuellste Position, um den Startpunkt präzise zu setzen
      final currentPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _stepStartPosition = currentPosition;
        _distanceTraveled = 0; // Setzt den Fortschritt für den aktuellen Schritt zurück
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Startpunkt neu kalibriert!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler: Position konnte nicht ermittelt werden.')),
      );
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

  Widget _buildBody(PathStep currentStep, double targetAngle, double progress) {
    if (_isLoading) {
      return const Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text("Warte auf GPS-Signal...", style: TextStyle(color: Colors.white70)),
        ],
      ));
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 50),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent, fontSize: 18),
              ),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _initializeAndStartListeners, child: const Text("Erneut versuchen"))
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(flex: 2),
        _buildInstructionCard(currentStep),
        OutlinedButton.icon(
          icon: const Icon(Icons.my_location),
          label: const Text("Startpunkt hier setzen"),
          onPressed: _resetStep,
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white70),
        ),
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
    // Logik zur Farbbestimmung
    Color arrowColor = Colors.amber;
    if (_heading != null) {
      double headingDifference = (targetAngle - _heading!).abs();
      if (headingDifference > 180) {
        headingDifference = 360 - headingDifference;
      }
      if (headingDifference <= _directionTolerance) {
        arrowColor = Colors.greenAccent; // Grün, wenn die Richtung stimmt
      } else if (headingDifference <= 45) {
        arrowColor = Colors.yellow; // Gelb, wenn man nah dran ist
      }
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        // ... (Kompassrose und Nordpfeil bleiben gleich) ...
        // Gelber Pfeil, der die Zielrichtung anzeigt
        Transform.rotate(
          angle: (targetAngle * (pi / 180)),
          child: Icon(
            Icons.keyboard_arrow_up_rounded, 
            size: 80, 
            color: arrowColor, // <-- HIER DIE DYNAMISCHE FARBE VERWENDEN
          ),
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
