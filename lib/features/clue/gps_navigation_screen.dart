// lib/features/clue/gps_navigation_screen.dart

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:clue_master/core/services/sound_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_svg/flutter_svg.dart';

class GpsNavigationScreen extends StatefulWidget {
  final Clue clue;
  const GpsNavigationScreen({super.key, required this.clue});

  @override
  State<GpsNavigationScreen> createState() => _GpsNavigationScreenState();
}

class _GpsNavigationScreenState extends State<GpsNavigationScreen> {
  final SoundService _soundService = SoundService();
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<CompassEvent>? _compassStream;

  // Timer und Flags für automatisches Freischalten
  Timer? _arrivalTimer;
  bool _isCompleting = false;

  double _distanceInMeters = double.infinity;
  double? _heading = 0;
  double? _bearing;
  bool _isNearby = false;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    
    _initializeAndStartListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _compassStream?.cancel();
    _arrivalTimer?.cancel();
    _soundService.dispose();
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
        _errorMessage =
            'Bitte aktiviere die Standortdienste (GPS) auf deinem Gerät.';
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Die App benötigt eine Standort-Berechtigung, um dieses Rätsel zu lösen.';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Standort-Berechtigung wurde dauerhaft verweigert. Bitte in den App-Einstellungen ändern.';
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

    _positionStream = Geolocator.getPositionStream(
            locationSettings: locationSettings)
        .listen((Position? position) {
      if (position != null &&
          widget.clue.latitude != null &&
          widget.clue.longitude != null &&
          mounted) {
        final newBearing = Geolocator.bearingBetween(
          position.latitude,
          position.longitude,
          widget.clue.latitude!,
          widget.clue.longitude!,
        );

        final newDistance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          widget.clue.latitude!,
          widget.clue.longitude!,
        );

        

        setState(() {
          _distanceInMeters = newDistance;
          _bearing = newBearing;
          _isNearby = newDistance <= (widget.clue.radius ?? 15);

          // Logik für automatisches Freischalten
          if (_isNearby && !_isCompleting) {
            _startArrivalTimer();
          } else if (!_isNearby) {
            _cancelArrivalTimer();
          }
        });
      }
    }, onError: (error) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'GPS-Signal verloren. Versuche, dich im Freien neu zu positionieren.';
        });
      }
    });
  }

  void _startArrivalTimer() {
    if (_arrivalTimer?.isActive ?? false) return; // Verhindert mehrere Timer

    setState(() => _isCompleting = true);
    _arrivalTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _isNearby) { // Erneute Prüfung, ob immer noch im Ziel
        _soundService.playSound(SoundEffect.success);
        Vibration.vibrate(duration: 300);
        Navigator.pop(context, true);
      } else {
        // Wenn der Spieler den Bereich verlassen hat, Timer abbrechen
        _cancelArrivalTimer();
      }
    });
  }

  void _cancelArrivalTimer() {
    _arrivalTimer?.cancel();
    if (mounted && _isCompleting) {
      setState(() => _isCompleting = false);
    }
  }


  Color _getDistanceColor() {
    if (_isNearby) return Colors.greenAccent;
    if (_distanceInMeters < (widget.clue.radius ?? 15) * 3) return Colors.yellow;
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final hasCustomBackground = widget.clue.backgroundImagePath != null &&
        widget.clue.backgroundImagePath!.isNotEmpty;
    final ImageProvider backgroundImage;
    if (hasCustomBackground) {
      backgroundImage = FileImage(File(widget.clue.backgroundImagePath!));
    } else {
      backgroundImage =
          const AssetImage('assets/images/default_gps_background.jpg');
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.clue.name ?? 'GPS-Navigation'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: backgroundImage,
            fit: BoxFit.cover,
            colorFilter:
                ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
          ),
        ),
        child: _buildBody(),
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
              const Icon(Icons.error_outline,
                  color: Colors.redAccent, size: 60),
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

    return Stack(
      children: <Widget>[
        // Oberer Bereich für Distanzanzeige
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 80),
            child: Column(
              children: [
                Text(
                  'Distanz zum Ziel',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        shadows: [
                          const Shadow(blurRadius: 8, color: Colors.black87)
                        ],
                      ),
                ),
                const SizedBox(height: 8),
                _distanceInMeters == double.infinity
                    ? Column(
                        children: [
                          Text(
                            'Suche GPS-Signal...',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Colors.white70,
                                ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Für besseren Empfang unter freien Himmel begeben.',
                            style:
                                TextStyle(fontSize: 12, color: Colors.white54),
                          ),
                        ],
                      )
                    : Text(
                        '${_distanceInMeters.toStringAsFixed(0)} Meter',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: _getDistanceColor(),
                              fontWeight: FontWeight.w900,
                              shadows: [
                                const Shadow(blurRadius: 10, color: Colors.black)
                              ],
                            ),
                      ),
              ],
            ),
          ),
        ),

        // Zentraler Bereich für den Kompass
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: ((_heading ?? 0) * (pi / 180) * -1),
                child: SvgPicture.asset(
                  'assets/images/compass_rose.svg',
                  width: 300,
                  height: 300,
                ),
              ),
              Transform.rotate(
                angle: (((_bearing ?? 0) - (_heading ?? 0)) * (pi / 180)),
                child: Icon(
                  Icons.navigation_rounded,
                  size: 100,
                  color: Colors.amber,
                  shadows: [
                    const Shadow(blurRadius: 6, color: Colors.black87)
                  ],
                ),
              ),
            ],
          ),
        ),
        
        // Unterer Bereich für Ankunfts-Bestätigung
        if (_isCompleting)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: Card(
                color: Colors.green.withOpacity(0.8),
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(width: 16),
                      Text("Ankunft wird bestätigt...", style: TextStyle(color: Colors.white, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
