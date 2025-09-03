// lib/features/admin/admin_geofence_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/hunt.dart';
import 'admin_geofence_editor_screen.dart';
import 'state/hunt_provider.dart';

/// Ein Bildschirm, der eine Liste aller [GeofenceTrigger] für eine Jagd anzeigt.
///
/// Dieses Widget ist als [StatelessWidget] implementiert, da es seinen Zustand
/// über den [HuntProvider] bezieht. Es ermöglicht das Erstellen, Bearbeiten
/// und Löschen von Geofence-Triggern.
class AdminGeofenceListScreen extends StatelessWidget {
  /// Erstellt eine Instanz von [AdminGeofenceListScreen].
  const AdminGeofenceListScreen({super.key});

  /// Öffnet den [AdminGeofenceEditorScreen] zum Erstellen oder Bearbeiten eines Triggers.
  ///
  /// - [context]: Der BuildContext des aufrufenden Widgets.
  /// - [huntProvider]: Der Provider, der den Zustand der Jagd hält.
  /// - [existingTrigger]: Ein optionaler, bereits existierender Trigger, der bearbeitet werden soll.
  Future<void> _openEditor(BuildContext context, HuntProvider huntProvider, {GeofenceTrigger? existingTrigger}) async {
    final hunt = huntProvider.hunt;
    // Erstellt eine bearbeitbare Kopie der aktuellen Trigger-Liste.
    List<GeofenceTrigger> editableTriggers = List.from(hunt.geofenceTriggers);

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminGeofenceEditorScreen(
          existingTrigger: existingTrigger,
          hunt: hunt,
          existingTriggerIds: editableTriggers.map((t) => t.id).toList(),
          onSave: (newTrigger) {
            // Die lokale, bearbeitbare Liste wird aktualisiert.
            final index = editableTriggers.indexWhere((t) => t.id == newTrigger.id);
            if (index != -1) {
              editableTriggers[index] = newTrigger;
            } else {
              editableTriggers.add(newTrigger);
            }
            // Die komplette, modifizierte Liste wird an den Provider übergeben, der speichert.
            huntProvider.updateGeofences(editableTriggers);
            
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Änderungen gespeichert.'),
                    duration: Duration(seconds: 1)),
              );
            }
          },
        ),
      ),
    );
  }

  /// Löscht einen Geofence-Trigger nach Bestätigung durch den Benutzer.
  ///
  /// - [context]: Der BuildContext des aufrufenden Widgets.
  /// - [huntProvider]: Der Provider, der den Zustand der Jagd hält.
  /// - [triggerToDelete]: Der zu löschende Trigger.
  Future<void> _deleteTrigger(BuildContext context, HuntProvider huntProvider, GeofenceTrigger triggerToDelete) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text('Trigger "${triggerToDelete.id}" wirklich löschen?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('LÖSCHEN')),
        ],
      ),
    );

    if (confirm == true) {
      List<GeofenceTrigger> updatedTriggers = List.from(huntProvider.hunt.geofenceTriggers);
      updatedTriggers.removeWhere((t) => t.id == triggerToDelete.id);
      // Speichert die neue Liste nach dem Löschen über den Provider.
      await huntProvider.updateGeofences(updatedTriggers);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Verwendet einen Consumer, um auf Änderungen im HuntProvider zu reagieren
    // und die Liste der Trigger immer aktuell zu halten.
    return Consumer<HuntProvider>(
      builder: (context, huntProvider, child) {
        final triggers = huntProvider.hunt.geofenceTriggers;

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: const Text('Neuer Trigger'),
            onPressed: () => _openEditor(context, huntProvider),
          ),
          body: triggers.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Noch keine Trigger erstellt.\nEin Trigger löst automatisch eine Nachricht aus, wenn der Spieler einen bestimmten Ort betritt.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80), // Platz für FAB
                  itemCount: triggers.length,
                  itemBuilder: (context, index) {
                    final trigger = triggers[index];
                    return ListTile(
                      leading: const Icon(Icons.location_searching, size: 40),
                      title: Text('ID: ${trigger.id}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(trigger.message, maxLines: 2, overflow: TextOverflow.ellipsis),
                          if (trigger.mediaType != null && trigger.mediaContentPath != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(_getMediaIcon(trigger.mediaType!), size: 16, color: Colors.grey),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${trigger.mediaType}: ${trigger.mediaContentPath!.split('/').last}',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (trigger.autoPlayMedia)
                                  const Icon(Icons.play_circle_fill, size: 16, color: Colors.green),
                              ],
                            ),
                          ],
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_note),
                            tooltip: 'Bearbeiten',
                            onPressed: () => _openEditor(context, huntProvider, existingTrigger: trigger),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
                            tooltip: 'Löschen',
                            onPressed: () => _deleteTrigger(context, huntProvider, trigger),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  /// Gibt das passende Icon für einen gegebenen Medientyp zurück.
  IconData _getMediaIcon(String mediaType) {
    switch (mediaType) {
      case 'image':
        return Icons.image;
      case 'video':
        return Icons.videocam;
      case 'audio':
        return Icons.audiotrack;
      default:
        return Icons.broken_image;
    }
  }
}