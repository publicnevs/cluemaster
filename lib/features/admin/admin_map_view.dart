import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/features/admin/state/clue_editor_model.dart';
import 'package:clue_master/features/admin/admin_editor_screen.dart';
import '../../data/models/hunt.dart';
import 'state/hunt_provider.dart';

class AdminMapView extends StatelessWidget {
  const AdminMapView({super.key});

  @override
  Widget build(BuildContext context) {
    final huntProvider = Provider.of<HuntProvider>(context);
    final hunt = huntProvider.hunt;

    final stationPoints = hunt.clues.values
        .where((clue) => clue.latitude != null && clue.longitude != null)
        .map((clue) => LatLng(clue.latitude!, clue.longitude!))
        .toList();

    final geofencePoints = hunt.geofenceTriggers
        .map((trigger) => LatLng(trigger.latitude, trigger.longitude))
        .toList();

    final allPoints = [...stationPoints, ...geofencePoints];
    final bounds = allPoints.isNotEmpty ? LatLngBounds.fromPoints(allPoints) : null;

    return FlutterMap(
      options: MapOptions(
        initialCenter: bounds?.center ?? const LatLng(52.26, 10.52), // Standard: Braunschweig
        initialZoom: 13,
        cameraConstraint: bounds != null ? CameraConstraint.contain(bounds: bounds) : const CameraConstraint.unconstrained(),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        ),
        // Geofence Kreise
        CircleLayer(
          circles: hunt.geofenceTriggers.map((trigger) {
            return CircleMarker(
              point: LatLng(trigger.latitude, trigger.longitude),
              radius: trigger.radius,
              useRadiusInMeter: true,
              color: Colors.blue.withOpacity(0.3),
              borderColor: Colors.blue.shade800,
              borderStrokeWidth: 2,
            );
          }).toList(),
        ),
        // Verbindungslinien
        PolylineLayer(
          polylines: [
            Polyline(
              points: hunt.clueOrder
                  .map((code) => hunt.clues[code])
                  .where((clue) => clue != null && clue.latitude != null && clue.longitude != null)
                  .map((clue) => LatLng(clue!.latitude!, clue!.longitude!))
                  .toList(),
              strokeWidth: 3.0,
              color: Colors.red.withOpacity(0.8),
            ),
          ],
        ),
        // Stations-Pins
        MarkerLayer(
          markers: hunt.clues.values
              .where((clue) => clue.latitude != null && clue.longitude != null)
              .map((clue) {
            return Marker(
              width: 80.0,
              height: 80.0,
              point: LatLng(clue.latitude!, clue.longitude!),
              child: GestureDetector(
                onTap: () async {
                  await Navigator.push<Map<String, Clue>>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider.value(
                        value: huntProvider,
                        child: ChangeNotifierProvider(
                          create: (_) => ClueEditorModel()..initialize(hunt.clues[clue.code]!),
                          child: AdminEditorScreen(
                            hunt: hunt,
                            codeToEdit: clue.code,
                            existingCodes: hunt.clues.keys.toList(),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: Column(
                  children: [
                    const Icon(Icons.location_pin, color: Colors.red, size: 40),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      color: Colors.white.withOpacity(0.7),
                      child: Text(
                        clue.name ?? clue.code,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}


