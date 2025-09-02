import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/features/admin/state/clue_editor_model.dart';
import 'package:clue_master/features/admin/widgets/map_picker_screen.dart';
import '../../data/models/hunt.dart';
import 'state/hunt_provider.dart';
import 'dart:math' as math;

class AdminMapView extends StatefulWidget {
  const AdminMapView({super.key});

  @override
  State<AdminMapView> createState() => _AdminMapViewState();
}

class _AdminMapViewState extends State<AdminMapView> {
  final MapController _mapController = MapController();
  final Map<String, Offset> _virtualPositions = {};
  bool _isLayoutInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _fitMapToBounds();
      }
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _fitMapToBounds() {
    final huntProvider = Provider.of<HuntProvider>(context, listen: false);
    final points = huntProvider.hunt.clues.values
        .where((clue) => clue.latitude != null && clue.longitude != null)
        .map((clue) => LatLng(clue.latitude!, clue.longitude!))
        .toList();

    if (points.isEmpty) return;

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

  void _initializeVirtualLayout(Hunt hunt, Size screenSize) {
    if (_isLayoutInitialized) return;
    final virtualClues = hunt.clues.values
        .where((c) => c.latitude == null || c.longitude == null)
        .toList();
    const double startX = 20.0;
    const double startY = 80.0;
    const double spacingX = 100.0;
    const double spacingY = 80.0;
    final int itemsPerRow =
        math.max(1, (screenSize.width - startX * 2) ~/ spacingX);

    for (int i = 0; i < virtualClues.length; i++) {
      final clue = virtualClues[i];
      final row = i ~/ itemsPerRow;
      final col = i % itemsPerRow;
      _virtualPositions[clue.code] = Offset(
        startX + col * spacingX,
        startY + row * spacingY,
      );
    }
    _isLayoutInitialized = true;
  }

  void _showContextMenu(BuildContext context, TapDownDetails details, Clue clue,
      HuntProvider provider) {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromLTWH(details.globalPosition.dx, details.globalPosition.dy, 30, 30),
      Offset.zero & overlay.size,
    );
    
    final bool hasPosition = clue.latitude != null && clue.longitude != null;
    final menuItems = <PopupMenuEntry<String>>[
      const PopupMenuItem<String>(
        value: 'assign_pos',
        child: ListTile(
            leading: Icon(Icons.add_location_alt_outlined),
            title: Text('Position festlegen/ändern')),
      ),
      const PopupMenuDivider(),
      const PopupMenuItem<String>(
        value: 'delete',
        child: ListTile(
            leading: Icon(Icons.delete_outline, color: Colors.redAccent),
            title: Text('Löschen', style: TextStyle(color: Colors.redAccent))),
      ),
    ];

    showMenu<String>(
      context: context,
      position: position,
      items: menuItems,
    ).then((value) {
      if (!mounted || value == null) return;
      switch (value) {
        case 'delete':
          _confirmDelete(context, clue, provider);
          break;
        case 'assign_pos':
          _assignPositionOnMap(context, clue, provider);
          break;
      }
    });
  }
  
  Future<void> _assignPositionOnMap(BuildContext context, Clue clue, HuntProvider provider) async {
    final result = await Navigator.push<MapPickerResult>(
      context,
      MaterialPageRoute(builder: (_) => MapPickerScreen(initialPoint: clue.latitude != null ? LatLng(clue.latitude!, clue.longitude!) : null)),
    );
    if(result != null && mounted) {
      provider.assignGpsToStation(clue.code, result.point.latitude, result.point.longitude);
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, Clue clue, HuntProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Station löschen?'),
        content: Text(
            'Möchtest du die Station "${clue.name ?? clue.code}" wirklich endgültig löschen? Der Pfad wird automatisch neu verknüpft.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Löschen',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirm == true) {
      provider.deleteStation(clue.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final huntProvider = Provider.of<HuntProvider>(context);
    final hunt = huntProvider.hunt;

    final stationMarkers = hunt.clues.values
        .where((clue) => clue.latitude != null && clue.longitude != null)
        .map((clue) => _buildGpsMarker(context, clue, huntProvider))
        .toList();

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: LatLng(52.26, 10.52),
              initialZoom: 13,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: hunt.clueOrder
                        .map((code) => hunt.clues[code])
                        .where((clue) =>
                            clue != null &&
                            clue.latitude != null &&
                            clue.longitude != null)
                        .map((clue) => LatLng(clue!.latitude!, clue.longitude!))
                        .toList(),
                    strokeWidth: 3.0,
                    color: Colors.red.withAlpha((255 * 0.8).round()),
                  ),
                ],
              ),
              MarkerLayer(markers: stationMarkers),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _fitMapToBounds,
        tooltip: 'Ansicht zentrieren',
        child: const Icon(Icons.center_focus_strong),
      ),
    );
  }

  Widget _buildMarkerWidget(BuildContext context, Clue clue,
      {bool isVirtual = false, bool isFeedback = false}) {
    return Tooltip(
      message: clue.name ?? clue.code,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isFeedback
                ? Colors.blue.withAlpha((255 * 0.9).round())
                : Colors.black.withAlpha((255 * 0.7).round()),
            shape: BoxShape.circle,
            border: Border.all(color: isVirtual ? Colors.cyan : Colors.red, width: 1.5),
          ),
          child: Text(
            clue.code,
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Marker _buildGpsMarker(
      BuildContext context, Clue clue, HuntProvider huntProvider) {
    return Marker(
      width: 60.0,
      height: 60.0,
      point: LatLng(clue.latitude!, clue.longitude!),
      child: GestureDetector(
        onTapDown: (details) =>
            _showContextMenu(context, details, clue, huntProvider),
        child: _buildMarkerWidget(context, clue),
      ),
    );
  }
}
