// lib/features/clue/gps_navigation_screen.dart

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:clue_master/data/models/clue.dart';

class GpsNavigationScreen extends StatefulWidget {
  final Clue clue;
  const GpsNavigationScreen({super.key, required this.clue});

  @override
  State<GpsNavigationScreen> createState() => _GpsNavigationScreenState();
}

class _GpsNavigationScreenState extends State<GpsNavigationScreen> {
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<CompassEvent>? _compassStream;

  double _distanceInMeters = double.infinity;
  double? _heading = 0;
  bool _isNearby = false;

  @override
  void initState() {
    super.initState();
    _startListeningToLocation();
    _startListeningToCompass();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _compassStream?.cancel();
    super.dispose();
  }

  void _startListeningToCompass() {
    if (FlutterCompass.events != null) {
      _compassStream = FlutterCompass.events!.listen((CompassEvent event) {
        if (mounted) {
          setState(() {
            _heading = event.heading;
          });
        }
      });
    }
  }

  void _startListeningToLocation() async {
    // ... (Logik zur Berechtigungsabfrage bleibt gleich) ...
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    
    if (permission == LocationPermission.deniedForever) return;

    // KORRIGIERT: Distance-Filter für maximale Genauigkeit auf 0 gesetzt.
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    );

    _positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings)
            .listen((Position? position) {
      if (position != null && widget.clue.latitude != null && widget.clue.longitude != null && mounted) {
        setState(() {
          _distanceInMeters = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            widget.clue.latitude!,
            widget.clue.longitude!,
          );
          _isNearby = _distanceInMeters <= (widget.clue.radius ?? 15);
        });
      }
    });
  }

  // NEU: Logik für die dynamische Textfarbe
  Color _getDistanceColor() {
    if (_isNearby) return Colors.greenAccent;
    if (_distanceInMeters < (widget.clue.radius ?? 15) * 3) return Colors.yellow;
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final backgroundImage = widget.clue.backgroundImagePath != null && widget.clue.backgroundImagePath!.isNotEmpty
        ? FileImage(File(widget.clue.backgroundImagePath!))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.clue.name ?? 'GPS-Navigation'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      // KORRIGIERT: Das gesamte Body-Layout wurde für das neue Design überarbeitet.
      body: Container(
        decoration: BoxDecoration(
          image: backgroundImage != null 
            ? DecorationImage(
                image: backgroundImage,
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
              )
            : null,
          gradient: backgroundImage == null 
            ? LinearGradient(
                colors: [Colors.blue.shade900, Colors.black],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
            : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Spacer(),
            Text(
              'Distanz zum Ziel',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                shadows: [const Shadow(blurRadius: 8, color: Colors.black87)],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _distanceInMeters == double.infinity 
                  ? 'suche Signal...' 
                  : '${_distanceInMeters.toStringAsFixed(0)} Meter',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: _getDistanceColor(), // Dynamische Farbe
                    fontWeight: FontWeight.w900,
                    shadows: [const Shadow(blurRadius: 10, color: Colors.black)],
                  ),
            ),
            const Spacer(),
            // Stack für Kompassrose und Nadel
            Stack(
              alignment: Alignment.center,
              children: [
                // 1. Die Kompassrose (Hintergrund)
                Image.asset(
                  'assets/images/compass_rose.png',
                  width: 300,
                  height: 300,
                  color: Colors.white.withOpacity(0.5), // Leicht transparent
                ),
                // 2. Die Kompassnadel (Vordergrund)
                Transform.rotate(
                  angle: ((_heading ?? 0) * (pi / 180) * -1),
                  child: Image.asset(
                    'assets/images/compass_needle.png',
                    width: 250,
                    height: 250,
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (_isNearby)
              ElevatedButton.icon(
                icon: const Icon(Icons.lock_open),
                label: const Text('Hinweis freischalten'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  Navigator.pop(context, true); 
                },
              ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}