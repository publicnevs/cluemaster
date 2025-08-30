import 'package:clue_master/data/models/hunt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class GeofenceMapScreen extends StatelessWidget {
  final List<GeofenceTrigger> geofences;

  const GeofenceMapScreen({Key? key, required this.geofences}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Geofence Map'),
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: geofences.isNotEmpty
              ? LatLng(geofences.first.latitude, geofences.first.longitude)
              : LatLng(51.5, -0.09),
          initialZoom: 13.0,
        ),
        children: [
          TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            subdomains: ['a', 'b', 'c'],
          ),
          CircleLayer(
            circles: geofences.map((geofence) {
              return CircleMarker(
                point: LatLng(geofence.latitude, geofence.longitude),
                color: Colors.blue.withOpacity(0.5),
                borderColor: Colors.blue,
                borderStrokeWidth: 2,
                useRadiusInMeter: true,
                radius: geofence.radius,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}