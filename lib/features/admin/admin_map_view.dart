

// lib/features/admin/admin_map_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_dragmarker/flutter_map_dragmarker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'state/hunt_provider.dart';
import 'state/desktop_editor_provider.dart';
import '../../data/models/hunt.dart';
import '../../data/models/clue.dart';

/// Eine interaktive Kartenansicht für Administratoren zur Verwaltung von GPS-basierten Stationen.
///
/// Zeigt alle Stationen mit GPS-Koordinaten als verschiebbare Marker an.
/// Ermöglicht das Zuweisen von GPS-Koordinaten zu einer ausgewählten Station
/// durch Tippen auf die Karte oder durch Verschieben eines Markers.
class AdminMapView extends StatefulWidget {
  /// Erstellt eine Instanz von [AdminMapView].
  const AdminMapView({super.key});

  @override
  State<AdminMapView> createState() => _AdminMapViewState();
}

class _AdminMapViewState extends State<AdminMapView> {
  final MapController _mapController = MapController();

  /// Passt den Kartenausschnitt so an, dass alle GPS-Punkte der Jagd sichtbar sind.
  void _fitMapToBounds(Hunt hunt) {
    final points = hunt.clues.values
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
    final huntProvider = context.watch<HuntProvider>();
    final hunt = huntProvider.hunt;
    final selected = context.watch<DesktopEditorProvider>().selectedClue;

    if (hunt == null) {
      return const Center(child: Text("Keine Mission ausgewählt"));
    }

    final dragMarkers = hunt.clues.values
        .where((c) => c.latitude != null && c.longitude != null)
        .map(
          (c) => _buildDragMarker(
            context,
            c,
            huntProvider,
            isSelected: selected != null && selected.code == c.code,
          ),
        )
        .toList();

    final orderPoints = hunt.clueOrder
        .map((code) => hunt.clues[code])
        .whereType<Clue>()
        .where((clue) => clue.latitude != null && clue.longitude != null)
        .map((clue) => LatLng(clue.latitude!, clue.longitude!))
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
            if (orderPoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: orderPoints,
                    strokeWidth: 3.0,
                  ),
                ],
              ),
            DragMarkers(markers: dragMarkers),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.extended(
                heroTag: "centerToSelectedAdmin",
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
                heroTag: "fitBoundsAdmin",
                onPressed: () => _fitMapToBounds(hunt),
                tooltip: 'Ansicht zentrieren',
                child: const Icon(Icons.center_focus_strong),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Erstellt einen einzelnen, verschiebbaren Marker für einen Hinweis.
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
      builder: (ctx, pos, isDragging) => GestureDetector(
        child: _buildMarkerWidget(
          ctx,
          clue,
          isSelected: isSelected,
          isDragging: isDragging,
        ),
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

  /// Baut das visuelle Widget für einen Kartenmarker.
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
    final bg = bgBase.withValues(alpha: 0.85);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(isDragging ? Icons.edit_location : Icons.location_on, size: baseSize),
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
