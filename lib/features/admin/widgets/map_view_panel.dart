import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_dragmarker/flutter_map_dragmarker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../state/desktop_editor_provider.dart';
import '../state/hunt_provider.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';

/// OSM-Karte mit:
/// - allen Stationen als draggable Marker
/// - Tap-to-Set (setzt Position der selektierten Station)
/// - FAB: "Position = Kartenmitte" + "Fit Bounds"
class MapViewPanel extends StatefulWidget {
  final Hunt? hunt;
  const MapViewPanel({super.key, required this.hunt});

  @override
  State<MapViewPanel> createState() => _MapViewPanelState();
}

class _MapViewPanelState extends State<MapViewPanel> {
  final MapController _mapController = MapController();

  void _fitMapToBounds() {
    if (widget.hunt == null) return;

    final points = widget.hunt!.clues.values
        .where((c) => c.latitude != null && c.longitude != null)
        .map((c) => LatLng(c.latitude!, c.longitude!))
        .toList();

    if (points.isEmpty) return;

    final bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(48)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hunt == null) {
      return const Center(child: Text("Keine Mission ausgewählt"));
    }

    // WICHTIG: Verwende listen: false in Build-Methoden für Aktionen,
    // aber listen: true für UI-Updates.
    final huntProvider = context.read<HuntProvider>();
    final selectedClue = context.watch<DesktopEditorProvider>().selectedClue;

    final dragMarkers = widget.hunt!.clues.values
        .where((c) => c.latitude != null && c.longitude != null)
        .map(
          (c) => _buildDragMarker(
            context,
            c,
            huntProvider,
            isSelected: selectedClue != null && selectedClue.code == c.code,
          ),
        )
        .toList();

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: const LatLng(52.26, 10.52),
            initialZoom: 13,
            onTap: (tapPos, latLng) {
              final sel = context.read<DesktopEditorProvider>().selectedClue;
              if (sel != null) {
                huntProvider.assignGpsToStation(
                  sel.code,
                  latLng.latitude,
                  latLng.longitude,
                );
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            ),
            DragMarkers(markers: dragMarkers),
          ],
        ),

        // FABs
        Positioned(
          right: 16,
          bottom: 16,
          // KORREKTUR: ListView statt Column, um Overflows zu verhindern
          child: SizedBox(
            // Beschränke die Höhe, damit die ListView nicht unendlich wächst
            height: 150, 
            child: ListView(
              shrinkWrap: true,
              children: [
                FloatingActionButton.extended(
                  heroTag: "centerToSelectedAdminMap",
                  onPressed: () {
                    final sel =
                        context.read<DesktopEditorProvider>().selectedClue;
                    if (sel == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Bitte zuerst eine Station auswählen.'),
                        ),
                      );
                      return;
                    }
                    final center = _mapController.camera.center;
                    huntProvider.assignGpsToStation(
                      sel.code,
                      center.latitude,
                      center.longitude,
                    );
                  },
                  label: const Text('Position = Kartenmitte'),
                  icon: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 12),
                FloatingActionButton(
                  heroTag: "fitBoundsAdminMap",
                  onPressed: _fitMapToBounds,
                  tooltip: 'Ansicht zentrieren',
                  child: const Icon(Icons.center_focus_strong),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  DragMarker _buildDragMarker(
    BuildContext context,
    Clue clue,
    HuntProvider huntProvider, {
    bool isSelected = false,
  }) {
    return DragMarker(
      key: GlobalKey<DragMarkerWidgetState>(),
      point: LatLng(clue.latitude!, clue.longitude!),
      size: const Size(60, 60),
      offset: const Offset(0, -20),
      builder: (ctx, pos, isDragging) => _buildMarkerWidget(
        ctx,
        clue,
        isSelected: isSelected,
        isDragging: isDragging,
      ),
      onDragEnd: (details, newLatLng) {
        huntProvider.assignGpsToStation(
          clue.code,
          newLatLng.latitude,
          newLatLng.longitude,
        );
      },
    );
  }

  Widget _buildMarkerWidget(
    BuildContext context,
    Clue clue, {
    bool isSelected = false,
    bool isDragging = false,
  }) {
    final baseSize = isSelected ? 42.0 : 34.0;
    final labelStyle = TextStyle(
      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
    );
    final bgBase = Theme.of(context).colorScheme.surface;
    final bg = bgBase.withAlpha((255 * 0.85).toInt());

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isDragging ? Icons.edit_location : Icons.location_on,
          size: baseSize,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
            border: isSelected ? Border.all(width: 2) : null,
          ),
          child: Text(
            (clue.name ?? clue.code),
            textAlign: TextAlign.center,
            style: labelStyle,
          ),
        ),
      ],
    );
  }
}

