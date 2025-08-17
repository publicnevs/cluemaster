// lib/features/admin/admin_flow_screen.dart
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
    final startKey = clues.keys.contains('START') ? 'START' : (clues.isNotEmpty ? clues.keys.first : null);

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
    if (startKey != null) walk(startKey);
    // Nicht erreichbare Knoten anhängen
    for (final k in clues.keys) {
      if (!seen.contains(k)) ordered.add(k);
    }

    // 2) „Lose“ Geofences finden (keine rewardClueCode-Verknüpfung etc.)
    final unlinkedGeofences = hunt.geofenceTriggers.where((g) => g.rewardClueCode == null || g.rewardClueCode!.isEmpty).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Flow – ${hunt.name}')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _FlowHeaderCard(hunt: hunt),
          const SizedBox(height: 8),
          for (final code in ordered) ...[
            _FlowNodeCard(
              code: code,
              clue: clues[code]!,
              onOpen: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => AdminEditorScreen(
                    hunt: hunt,
                    codeToEdit: code,
                    onSave: (_) {}, // Änderungen speichert dein Dashboard; hier reicht Öffnen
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
      child: ListTile(
        leading: const Icon(Icons.flag_outlined),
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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_iconForClue(clue)),
              title: Text(code, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(_subtitleForClue(clue)),
              trailing: IconButton(icon: const Icon(Icons.edit), onPressed: onOpen),
            ),
            if (clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty && !clue.isFinalClue)
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Icon(Icons.arrow_downward, size: 18),
                  Text('Nächster: ${clue.nextClueCode}'),
                ],
              ),
            if (hasBranch) ...[
              const SizedBox(height: 8),
              Text('Verzweigungen:', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final b in clue.decisionNextClueCodes!) Chip(label: Text(b)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconForClue(Clue c) {
    if (c.isFinalClue) return Icons.emoji_events_outlined;
    switch (c.riddleType) {
      case RiddleType.GPS: return Icons.explore_outlined;
      case RiddleType.MULTIPLE_CHOICE: return Icons.list_alt_outlined;
      case RiddleType.DECISION: return Icons.alt_route;
      case RiddleType.TEXT: default: return Icons.extension_outlined;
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
      child: Icon(Icons.arrow_downward, size: 20, color: Theme.of(context).colorScheme.outline),
    );
  }
}
