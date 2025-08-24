// lib/features/admin/widgets/map_picker_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

// Ein einfaches Datenmodell für die Rückgabe der ausgewählten Werte
class MapPickerResult {
  final LatLng point;
  final double? radius;
  MapPickerResult({required this.point, this.radius});
}

class MapPickerScreen extends StatefulWidget {
  final LatLng? initialPoint;
  final double? initialRadius;

  const MapPickerScreen({
    super.key,
    this.initialPoint,
    this.initialRadius,
  });

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final MapController _mapController = MapController();
  late LatLng _currentCenter;
  late double _currentRadius;
  bool _isGeofenceMode = false;
  bool _satelliteView = false;

  @override
  void initState() {
    super.initState();
    _isGeofenceMode = widget.initialRadius != null;
    _currentRadius = widget.initialRadius ?? 50.0;
    
    // Setzt den Startpunkt der Karte
    if (widget.initialPoint != null) {
      _currentCenter = widget.initialPoint!;
    } else {
      // Standard-Startpunkt (Braunschweig), falls keine GPS-Position gefunden wird
      _currentCenter = LatLng(52.267, 10.523);
      _centerOnUserLocation();
    }
  }

  Future<void> _centerOnUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final userPosition = LatLng(position.latitude, position.longitude);
      setState(() {
        _currentCenter = userPosition;
      });
      _mapController.move(userPosition, 15.0);
    } catch (e) {
      // Bleibt beim Standardort, falls ein Fehler auftritt
    }
  }

  void _onMapPositionChanged(MapPosition pos, bool hasGesture) {
    if (hasGesture) {
      setState(() {
        _currentCenter = pos.center!;
      });
    }
  }

  void _confirmSelection() {
    final result = MapPickerResult(
      point: _currentCenter,
      radius: _isGeofenceMode ? _currentRadius : null,
    );
    debugPrint('Popping from map picker with result: ${result.point.latitude}, ${result.point.longitude}');
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isGeofenceMode ? 'Geofence platzieren' : 'Ort auswählen'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 15.0,
              onPositionChanged: _onMapPositionChanged,
            ),
            children: [
              // Wählt die Karten- oder Satellitenansicht
              TileLayer(
                urlTemplate: _satelliteView
                    ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                    : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              ),
              // Zeichnet den Radius-Kreis, nur im Geofence-Modus
              if (_isGeofenceMode)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _currentCenter,
                      radius: _currentRadius,
                      useRadiusInMeter: true,
                      color: Colors.blue.withOpacity(0.3),
                      borderColor: Colors.blue,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
            ],
          ),
          // Das Fadenkreuz in der Mitte
          const Center(
            child: Icon(Icons.gps_fixed, size: 40, color: Colors.redAccent),
          ),
          // UI-Elemente über der Karte
          Positioned(
            top: 10,
            right: 10,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'view_toggle',
                  mini: true,
                  onPressed: () => setState(() => _satelliteView = !_satelliteView),
                  child: Icon(_satelliteView ? Icons.map_outlined : Icons.satellite_alt_outlined),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: 'center_user',
                  mini: true,
                  onPressed: _centerOnUserLocation,
                  child: const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
          // Steuerung am unteren Rand
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Column(
              children: [
                if (_isGeofenceMode) _buildRadiusSlider(),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('Standort übernehmen'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: _confirmSelection,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadiusSlider() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Radius: ${_currentRadius.toInt()} Meter'),
            Slider(
              value: _currentRadius,
              min: 10,
              max: 200,
              divisions: 19,
              label: '${_currentRadius.toInt()}m',
              onChanged: (value) {
                setState(() {
                  _currentRadius = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}