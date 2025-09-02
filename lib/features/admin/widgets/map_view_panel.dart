import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';
import '../state/desktop_editor_provider.dart';

// Dies ist das wiederverwendbare Widget, das nur die Karte anzeigt.
class MapViewPanel extends StatefulWidget {
  final Hunt? hunt;

  const MapViewPanel({super.key, this.hunt});

  @override
  State<MapViewPanel> createState() => _MapViewPanelState();
}

class _MapViewPanelState extends State<MapViewPanel> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // Zentriert die Karte, wenn das Widget zum ersten Mal gebaut wird.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _fitMapToBounds();
      }
    });
  }

  @override
  void didUpdateWidget(covariant MapViewPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Zentriert die Karte jedes Mal neu, wenn eine neue Mission ausgewählt wird.
    if (widget.hunt?.name != oldWidget.hunt?.name) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _fitMapToBounds();
        }
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _fitMapToBounds() {
    if (widget.hunt == null) return;
    
    final points = widget.hunt!.clues.values
        .where((clue) => clue.latitude != null && clue.longitude != null)
        .map((clue) => LatLng(clue.latitude!, clue.longitude!))
        .toList();

    if (points.isEmpty) {
        _mapController.move(const LatLng(52.26, 10.52), 10.0); // Standardansicht Braunschweig
        return;
    };

    if (points.length == 1) {
      _mapController.move(points.first, 15.0);
    } else {
      final bounds = LatLngBounds.fromPoints(points);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(50.0),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hunt == null) {
      // Zeigt einen Platzhalter, wenn keine Mission ausgewählt ist.
      return const Center(child: Text("Keine Mission ausgewählt"));
    }

    final stationMarkers = widget.hunt!.clues.values
        .where((clue) => clue.latitude != null && clue.longitude != null)
        .map((clue) => _buildGpsMarker(context, clue))
        .toList();

    return FlutterMap(
      mapController: _mapController,
      options: const MapOptions(
        initialCenter: LatLng(52.26, 10.52), // Braunschweig
        initialZoom: 13,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        ),
        MarkerLayer(markers: stationMarkers),
      ],
    );
  }

  Marker _buildGpsMarker(BuildContext context, Clue clue) {
    return Marker(
      width: 40.0,
      height: 40.0,
      point: LatLng(clue.latitude!, clue.longitude!),
      child: GestureDetector(
        onTap: () {
          // Wählt die angeklickte Station im Provider aus
          context.read<DesktopEditorProvider>().selectClue(clue);
        },
        child: Tooltip(
          message: clue.name ?? clue.code,
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(180),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red, width: 2),
              ),
              child: Center(
                child: Icon(Icons.location_on, color: Colors.red, size: 20),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
