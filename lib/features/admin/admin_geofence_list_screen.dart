// lib/features/admin/admin_geofence_list_screen.dart

import 'package:clue_master/data/models/library_component.dart';
import 'package:clue_master/features/admin/library/library_browser_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/hunt.dart';
import 'admin_geofence_editor_screen.dart';
import 'state/hunt_provider.dart';

class AdminGeofenceListScreen extends StatelessWidget {
  const AdminGeofenceListScreen({super.key});

  Future<void> _openEditor(BuildContext context, HuntProvider huntProvider, {GeofenceTrigger? existingTrigger}) async {
    final hunt = huntProvider.hunt;
    List<GeofenceTrigger> editableTriggers = List.from(hunt.geofenceTriggers);

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminGeofenceEditorScreen(
          existingTrigger: existingTrigger,
          hunt: hunt,
          existingTriggerIds: editableTriggers.map((t) => t.id).toList(),
          onSave: (newTrigger) {
            final index = editableTriggers.indexWhere((t) => t.id == newTrigger.id);
            if (index != -1) {
              editableTriggers[index] = newTrigger;
            } else {
              editableTriggers.add(newTrigger);
            }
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
      huntProvider.deleteGeofence(triggerToDelete.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HuntProvider>(
      builder: (context, huntProvider, child) {
        final triggers = huntProvider.hunt.geofenceTriggers;

        return Scaffold(
          floatingActionButton: _buildFloatingActionButton(context, huntProvider),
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
                  padding: const EdgeInsets.only(bottom: 80),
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

  Widget _buildFloatingActionButton(BuildContext context, HuntProvider huntProvider) {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'new') {
          _openEditor(context, huntProvider);
        } else if (value == 'import') {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LibraryBrowserScreen(
                // *** HIER IST DIE ANPASSUNG FÜR DEN FILTER ***
                requiredComponentType: LibraryComponentType.geofence,
                onImportSelected: (component) {
                  // *** HIER IST DIE KORREKTUR FÜR DEN BUILD-FEHLER ***
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (component.type == LibraryComponentType.geofence) {
                      huntProvider.importComponent(component);
                       ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${component.displayName} importiert!'), backgroundColor: Colors.green),
                      );
                    } else {
                       ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fehler: Kann nur Geofences hier importieren.'), backgroundColor: Colors.orange),
                      );
                    }
                  });
                },
              ),
            ),
          );
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'new',
          child: ListTile(
            leading: Icon(Icons.add),
            title: Text('Neuen Geofence erstellen'),
          ),
        ),
        const PopupMenuItem<String>(
          value: 'import',
          child: ListTile(
            leading: Icon(Icons.download_for_offline_outlined),
            title: Text('Aus Bibliothek importieren'),
          ),
        ),
      ],
      child: const FloatingActionButton.extended(
        onPressed: null,
        label: Text('Hinzufügen'),
        icon: Icon(Icons.add),
      ),
    );
  }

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