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

  bool _isLoading = true;
  String? _errorMessage;

  // HINZUGEFÜGT: Für die Debug-Anzeige
  final bool _showDebugInfo = true;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _initializeAndStartListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _compassStream?.cancel();
    super.dispose();
  }

  Future<void> _initializeAndStartListeners() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Bitte aktiviere die Standortdienste (GPS) auf deinem Gerät.';
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Die App benötigt eine Standort-Berechtigung, um dieses Rätsel zu lösen.';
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

    _startCompassListener();
    _startLocationListener();
    setState(() => _isLoading = false);
  }

  void _startCompassListener() {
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

  void _startLocationListener() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    );

    _positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings)
            .listen((Position? position) {
      if (position != null && widget.clue.latitude != null && widget.clue.longitude != null && mounted) {
        setState(() {
          // HINZUGEFÜGT: Speichert die aktuelle Position für die Debug-Anzeige
          _currentPosition = position;
          _distanceInMeters = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            widget.clue.latitude!,
            widget.clue.longitude!,
          );
          _isNearby = _distanceInMeters <= (widget.clue.radius ?? 15);
        });
      }
    }, onError: (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'GPS-Signal verloren. Versuche, dich im Freien neu zu positionieren.';
        });
      }
    });
  }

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
        // HINZUGEFÜGT: Stack, um die Debug-Anzeige über alles zu legen
        child: Stack(
          children: [
            _buildBody(),
            if (_showDebugInfo) _buildDebugInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _initializeAndStartListeners,
                child: const Text('Erneut versuchen'),
              )
            ],
          ),
        ),
      );
    }

    return Column(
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
                color: _getDistanceColor(),
                fontWeight: FontWeight.w900,
                shadows: [const Shadow(blurRadius: 10, color: Colors.black)],
              ),
        ),
        const Spacer(),
        Stack(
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
    );
  }

  // HINZUGEFÜGT: Das neue Widget für die Debug-Anzeige
  Widget _buildDebugInfo() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        color: Colors.black.withOpacity(0.7),
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            const Text("--- DEBUG INFO ---", style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold)),
            Text("Aktuell: Lat=${_currentPosition?.latitude.toStringAsFixed(6) ?? 'N/A'}, Lon=${_currentPosition?.longitude.toStringAsFixed(6) ?? 'N/A'}", style: const TextStyle(fontSize: 10)),
            Text("Ziel:    Lat=${widget.clue.latitude?.toStringAsFixed(6) ?? 'N/A'}, Lon=${widget.clue.longitude?.toStringAsFixed(6) ?? 'N/A'}", style: const TextStyle(fontSize: 10)),
            Text("Heading: ${_heading?.toStringAsFixed(2) ?? 'N/A'}", style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
