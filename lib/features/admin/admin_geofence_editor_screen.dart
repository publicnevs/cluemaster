// lib/features/admin/admin_geofence_editor_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import 'package:clue_master/data/models/hunt.dart';

import 'widgets/item_selector_field.dart';

class AdminGeofenceEditorScreen extends StatefulWidget {
  final GeofenceTrigger? existingTrigger;
  final Hunt hunt;
  final Function(GeofenceTrigger) onSave;
  final List<String> existingTriggerIds;

  const AdminGeofenceEditorScreen({
    super.key,
    this.existingTrigger,
    required this.hunt,
    required this.onSave,
    required this.existingTriggerIds,
  });

  @override
  State<AdminGeofenceEditorScreen> createState() => _AdminGeofenceEditorScreenState();
}

class _AdminGeofenceEditorScreenState extends State<AdminGeofenceEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  late TextEditingController _idController;
  late TextEditingController _messageController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _radiusController;

  String? _selectedRewardItemId;
  bool _isFetchingLocation = false;

  bool get _isEditing => widget.existingTrigger != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTrigger;
    _idController = TextEditingController(text: t?.id ?? _uuid.v4().substring(0, 8));
    _messageController = TextEditingController(text: t?.message ?? '');
    _latitudeController = TextEditingController(text: t?.latitude.toString() ?? '');
    _longitudeController = TextEditingController(text: t?.longitude.toString() ?? '');
    _radiusController = TextEditingController(text: t?.radius.toString() ?? '20');
    _selectedRewardItemId = t?.rewardItemId;
  }

  @override
  void dispose() {
    _idController.dispose();
    _messageController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      final permission = await Permission.location.request();
      if (permission.isGranted) {
        final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        setState(() {
          _latitudeController.text = pos.latitude.toString();
          _longitudeController.text = pos.longitude.toString();
        });
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Standort-Berechtigung wurde verweigert.'),
          backgroundColor: Colors.red,
        ));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Standort konnte nicht abgerufen werden: $e'),
        backgroundColor: Colors.red,
      ));
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final trigger = GeofenceTrigger(
      id: _idController.text.trim(),
      message: _messageController.text.trim(),
      latitude: double.parse(_latitudeController.text.trim()),
      longitude: double.parse(_longitudeController.text.trim()),
      radius: double.parse(_radiusController.text.trim()),
      rewardItemId: _selectedRewardItemId, // nur ID setzen
      hasBeenTriggered: widget.existingTrigger?.hasBeenTriggered ?? false,
    );
    widget.onSave(trigger);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Trigger bearbeiten' : 'Neuer Trigger'),
        actions: [IconButton(onPressed: _save, icon: const Icon(Icons.save))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ID
            TextFormField(
              controller: _idController,
              decoration: const InputDecoration(
                labelText: 'Eindeutige ID',
                hintText: 'z. B. PARK_EINGANG (keine Leerzeichen)',
              ),
              validator: (value) {
                final id = value?.trim() ?? '';
                if (id.isEmpty) return 'Die ID darf nicht leer sein.';
                if (id.contains(' ')) return 'Die ID darf keine Leerzeichen enthalten.';
                final others = List<String>.from(widget.existingTriggerIds);
                if (_isEditing) {
                  others.remove(widget.existingTrigger!.id);
                }
                if (others.contains(id)) return 'Diese ID wird bereits verwendet.';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Nachricht
            TextFormField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Nachricht für den Spieler',
                hintText: 'z. B. Du hast eine versteckte Notiz gefunden!',
              ),
              maxLines: 3,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Bitte eine Nachricht angeben.' : null,
            ),
            const SizedBox(height: 16),

            // Koordinaten + Radius
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latitudeController,
                    decoration: const InputDecoration(labelText: 'Breite (Lat)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _longitudeController,
                    decoration: const InputDecoration(labelText: 'Länge (Lon)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _radiusController,
              decoration: const InputDecoration(labelText: 'Radius (m)'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                final txt = v?.trim() ?? '';
                if (txt.isEmpty) return 'Bitte Radius angeben.';
                final r = int.tryParse(txt);
                if (r == null || r <= 0) return 'Radius muss > 0 sein.';
                return null;
              },
            ),
            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: _isFetchingLocation ? null : _getCurrentLocation,
                icon: const Icon(Icons.my_location),
                label: Text(_isFetchingLocation ? 'ermittle Standort…' : 'Aktuellen Standort eintragen'),
              ),
            ),

            const SizedBox(height: 24),
            Text('Optionale Belohnung', style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 8),

            ItemSelectorField(
              hunt: widget.hunt,
              label: 'Belohnungs-Gegenstand',
              value: _selectedRewardItemId,
              onChanged: (id) => setState(() => _selectedRewardItemId = id),
              noneText: '— kein Item —',
            ),
          ],
        ),
      ),
    );
  }
}
