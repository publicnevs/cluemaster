import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../data/models/hunt.dart';
import '../state/desktop_editor_provider.dart';
import '../state/hunt_provider.dart';
import 'map_picker_screen.dart';

class GeofenceEditorPanel extends StatefulWidget {
  final GeofenceTrigger trigger;
  final Hunt hunt;

  const GeofenceEditorPanel({
    super.key,
    required this.trigger,
    required this.hunt,
  });

  @override
  State<GeofenceEditorPanel> createState() => _GeofenceEditorPanelState();
}

class _GeofenceEditorPanelState extends State<GeofenceEditorPanel> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _idController;
  late TextEditingController _messageController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _radiusController;
  late TextEditingController _notebookEntryController;
  String? _selectedRewardItemId;

  bool _isFetchingLocation = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void didUpdateWidget(covariant GeofenceEditorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger.id != oldWidget.trigger.id) {
      _initializeControllers();
    }
  }

  void _initializeControllers() {
    final trigger = widget.trigger;
    _idController = TextEditingController(text: trigger.id);
    _messageController = TextEditingController(text: trigger.message);
    _latitudeController = TextEditingController(text: trigger.latitude.toString());
    _longitudeController = TextEditingController(text: trigger.longitude.toString());
    _radiusController = TextEditingController(text: trigger.radius.toString());
    _notebookEntryController = TextEditingController(text: trigger.notebookEntry ?? '');
    _selectedRewardItemId = trigger.rewardItemId;
    setState(() {});
  }

  @override
  void dispose() {
    _idController.dispose();
    _messageController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    _notebookEntryController.dispose();
    super.dispose();
  }

  Future<void> _openMapPicker() async {
    final initialLat = double.tryParse(_latitudeController.text);
    final initialLon = double.tryParse(_longitudeController.text);
    final initialRad = double.tryParse(_radiusController.text);

    final result = await showDialog<MapPickerResult>(
      context: context,
      builder: (_) => Dialog(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.7,
          height: MediaQuery.of(context).size.height * 0.8,
          child: MapPickerScreen(
            initialPoint: (initialLat != null && initialLon != null) ? LatLng(initialLat, initialLon) : null,
            initialRadius: initialRad ?? 50.0,
          ),
        ),
      ),
    );

    if (result != null && mounted) {
      _latitudeController.text = result.point.latitude.toStringAsFixed(6);
      _longitudeController.text = result.point.longitude.toStringAsFixed(6);
      if (result.radius != null) {
        _radiusController.text = result.radius!.toInt().toString();
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _latitudeController.text = position.latitude.toString();
        _longitudeController.text = position.longitude.toString();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Standort konnte nicht abgerufen werden: $e')));
      }
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      final huntProvider = context.read<HuntProvider>();
      final updatedTriggers = List<GeofenceTrigger>.from(huntProvider.hunt.geofenceTriggers);
      final index = updatedTriggers.indexWhere((t) => t.id == widget.trigger.id);

      final newTrigger = GeofenceTrigger(
        id: _idController.text.trim(),
        message: _messageController.text.trim(),
        latitude: double.parse(_latitudeController.text.trim()),
        longitude: double.parse(_longitudeController.text.trim()),
        radius: double.parse(_radiusController.text.trim()),
        rewardItemId: _selectedRewardItemId,
        notebookEntry: _notebookEntryController.text.trim().isEmpty ? null : _notebookEntryController.text.trim(),
        hasBeenTriggered: widget.trigger.hasBeenTriggered,
      );

      if (index != -1) {
        updatedTriggers[index] = newTrigger;
        huntProvider.updateGeofences(updatedTriggers);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Geofence gespeichert!'), backgroundColor: Colors.green),
        );
      }
    }
  }

  void _discardChanges() {
    _initializeControllers();
  }

  Future<void> _deleteGeofence() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Geofence löschen?'),
        content: Text('Möchtest du den Geofence "${widget.trigger.id}" wirklich endgültig löschen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Abbrechen')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Löschen', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final huntProvider = context.read<HuntProvider>();
      final desktopProvider = context.read<DesktopEditorProvider>();
      desktopProvider.deleteSelectedGeofence(huntProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Geofence: ${_idController.text}'),
        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: 'Löschen',
            onPressed: _deleteGeofence,
          ),
          TextButton.icon(onPressed: _discardChanges, icon: const Icon(Icons.undo), label: const Text('Verwerfen')),
          const SizedBox(width: 8),
          FilledButton.icon(onPressed: _saveChanges, icon: const Icon(Icons.save), label: const Text('Speichern')),
          const SizedBox(width: 16),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            TextFormField(
              controller: _idController,
              decoration: const InputDecoration(labelText: 'Eindeutige ID'),
              validator: (value) {
                final id = value?.trim() ?? '';
                if (id.isEmpty) return 'Die ID darf nicht leer sein.';
                if (id.contains(' ')) return 'Die ID darf keine Leerzeichen enthalten.';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _messageController,
              decoration: const InputDecoration(labelText: 'Nachricht für den Spieler', alignLabelWithHint: true),
              maxLines: 4,
              validator: (v) => (v == null || v.isEmpty) ? 'Nachricht ist ein Pflichtfeld.' : null,
            ),
            const Divider(height: 40),
            Text('Standort & Radius', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.map_outlined),
              label: const Text('Ort auf Karte auswählen'),
              onPressed: _openMapPicker,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latitudeController,
                    decoration: const InputDecoration(labelText: 'Breitengrad (Latitude)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _longitudeController,
                    decoration: const InputDecoration(labelText: 'Längengrad (Longitude)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _radiusController,
              decoration: const InputDecoration(labelText: 'Radius in Metern'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 16),
            if (_isFetchingLocation) const Center(child: CircularProgressIndicator()) else OutlinedButton.icon(
              icon: const Icon(Icons.my_location),
              label: const Text('Aktuellen Standort eintragen'),
              onPressed: _getCurrentLocation,
            ),
            const Divider(height: 40),
            Text('Optionale Aktionen', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notebookEntryController,
              decoration: const InputDecoration(
                labelText: 'Eintrag für das Logbuch (optional)',
                hintText: 'Dieser Text wird beim Auslösen dem Logbuch hinzugefügt.',
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }
}