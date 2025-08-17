// lib/features/admin/admin_flow_screen.dart
import 'package:clue_master/core/services/clue_service.dart';
import 'package:flutter/material.dart';
import '../../data/models/hunt.dart';
import '../../data/models/clue.dart';
import '../admin/admin_editor_screen.dart';
import 'admin_geofence_editor_screen.dart';

class AdminFlowScreen extends StatelessWidget {
  final Hunt hunt;
  const AdminFlowScreen({super.key, required this.hunt});

  @override
  Widget build(BuildContext context) {
    // 1) Graph ableiten
    final clues = hunt.clues; // Map<String, Clue>
    final startKey = clues.keys.firstWhere((k) => k.toUpperCase() == 'START', orElse: () => clues.isNotEmpty ? clues.keys.first : '');


    // Knoten in Anzeige-Reihenfolge grob linearisieren:
    final ordered = <String>[];
    final seen = <String>{};
    void walk(String? code) {
      if (code == null || !clues.containsKey(code) || seen.contains(code)) return;
      seen.add(code);
      ordered.add(code);
      final c = clues[code]!;
      // Hauptkante
      if (c.nextClueCode != null && c.nextClueCode!.isNotEmpty) {
        walk(c.nextClueCode);
      }
      // Verzweigungen
      for (final b in (c.decisionNextClueCodes ?? const [])) {
        if (!seen.contains(b)) walk(b);
      }
    }
    if (startKey.isNotEmpty) walk(startKey);
    // Nicht erreichbare Knoten anhängen
    for (final k in clues.keys) {
      if (!seen.contains(k)) ordered.add(k);
    }

    // 2) „Lose“ Geofences finden
    final unlinkedGeofences = hunt.geofenceTriggers.where((g) => g.rewardClueCode == null || g.rewardClueCode!.isEmpty).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Flow – ${hunt.name}')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _FlowHeaderCard(hunt: hunt),
          _ArrowDown(),
          for (final code in ordered) ...[
            _FlowNodeCard(
              code: code,
              clue: clues[code]!,
              onOpen: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => AdminEditorScreen(
                    hunt: hunt,
                    codeToEdit: code,
                    // KORREKTUR: Hier wird jetzt das `existingClue` Objekt übergeben,
                    // damit der Editor weiß, welche Daten er anzeigen soll.
                    existingClue: hunt.clues[code],
                    onSave: (updatedMap) async {
                       // Diese onSave-Funktion ist eine vereinfachte Version der Logik
                       // aus dem Dashboard, damit Änderungen auch von hier aus
                       // gespeichert werden.
                       final clueService = ClueService();
                       final allHunts = await clueService.loadHunts();
                       final index = allHunts.indexWhere((h) => h.name == hunt.name);
                       if (index != -1) {
                         final updatedClues = Map<String, Clue>.from(allHunts[index].clues);
                          if (code != updatedMap.keys.first) {
                            updatedClues.remove(code);
                          }
                         updatedClues.addAll(updatedMap);
                         allHunts[index].clues = updatedClues;
                         await clueService.saveHunts(allHunts);
                       }
                    },
                    existingCodes: clues.keys.toList(),
                  ),
                ));
              },
            ),
            if (clues[code]!.isFinalClue == false) _ArrowDown(),
          ],
          const SizedBox(height: 16),
          if (unlinkedGeofences.isNotEmpty) ...[
            Text('Geofences ohne Zuordnung', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final g in unlinkedGeofences)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined, color: Colors.cyan),
                  title: Text(g.id),
                  subtitle: Text('Radius ${g.radius} m · ${g.latitude.toStringAsFixed(5)}, ${g.longitude.toStringAsFixed(5)}'),
                  trailing: const Icon(Icons.edit),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => AdminGeofenceEditorScreen(
                        existingTrigger: g,
                        hunt: hunt,
                        existingTriggerIds: hunt.geofenceTriggers.map((e) => e.id).toList(),
                        onSave: (_) {}, // Editor-Seite speichert selbst
                      ),
                    ));
                  },
                ),
              ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _FlowHeaderCard extends StatelessWidget {
  final Hunt hunt;
  const _FlowHeaderCard({required this.hunt});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withOpacity(0.3),
      child: ListTile(
        leading: const Icon(Icons.flag_outlined, color: Colors.greenAccent),
        title: const Text('Mission Start'),
        subtitle: Text(hunt.briefingText?.isNotEmpty == true ? 'Briefing vorhanden' : 'Kein Briefing'),
      ),
    );
  }
}

class _FlowNodeCard extends StatelessWidget {
  final String code;
  final Clue clue;
  final VoidCallback onOpen;
  const _FlowNodeCard({required this.code, required this.clue, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final hasBranch = (clue.decisionNextClueCodes ?? const []).isNotEmpty;
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_iconForClue(clue), size: 30),
              title: Text(code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text(_subtitleForClue(clue)),
              trailing: IconButton(icon: const Icon(Icons.edit_note_outlined), onPressed: onOpen),
            ),
            if (clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty && !clue.isFinalClue)
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Icon(Icons.arrow_right_alt_rounded, size: 18, color: Colors.white54),
                    Text('Nächster: ${clue.nextClueCode}'),
                  ],
                ),
              ),
            if (hasBranch) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Text('Verzweigungen:', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.amber[200])),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final b in clue.decisionNextClueCodes!) Chip(label: Text(b), backgroundColor: Colors.teal.withOpacity(0.3)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconForClue(Clue c) {
    if (c.isFinalClue) return Icons.emoji_events_outlined;
    if (c.isGpsRiddle) return Icons.explore_outlined;
    if (c.isDecisionRiddle) return Icons.alt_route;
    if (c.isRiddle) return Icons.extension_outlined;
    switch (c.type) {
      case 'image': return Icons.image_outlined;
      case 'audio': return Icons.audiotrack_outlined;
      case 'video': return Icons.movie_outlined;
      default: return Icons.description_outlined;
    }
  }

  String _subtitleForClue(Clue c) {
    final parts = <String>[];
    parts.add('Typ: ${c.type}');
    if (c.isRiddle) parts.add('Rätsel');
    if (c.requiredItemId != null) parts.add('braucht: ${c.requiredItemId}');
    if (c.rewardItemId != null) parts.add('gibt: ${c.rewardItemId}');
    return parts.join(' · ');
  }
}

class _ArrowDown extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: Icon(Icons.arrow_downward, size: 20, color: Theme.of(context).colorScheme.outline),
      ),
    );
  }
}