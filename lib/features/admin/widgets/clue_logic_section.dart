// lib/features/admin/widgets/clue_logic_section.dart

import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';
import '../state/clue_editor_model.dart';

class ClueLogicSection extends StatelessWidget {
  final ClueEditorModel model;
  final List<Item> allItems;
  final VoidCallback onAddItemInteraction;
  final Function(ItemInteraction) onEditItemInteraction;
  final Function(ItemInteraction) onRemoveItemInteraction;

  const ClueLogicSection({
    super.key,
    required this.model,
    required this.allItems,
    required this.onAddItemInteraction,
    required this.onEditItemInteraction,
    required this.onRemoveItemInteraction,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader(context, 'Missions-Verlauf'),
        CheckboxListTile(
          title: const Text('Dies ist die finale Station der Mission'),
          value: model.clue.isFinalClue,
          onChanged: (value) {
            model.updateLogicData({'isFinalClue': value ?? false});
          },
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        // ENTFERNT: Die Felder für 'nextClueCode' und 'autoTriggerNextClue' sind hier weg
        const Divider(height: 40, thickness: 1),
        _buildItemInteractionsSection(context),
      ],
    );
  }

  Widget _buildItemInteractionsSection(BuildContext context) {
    // Diese Methode bleibt unverändert
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Interaktive Gegenstände (Optional)'),
        Text(
          'Definiere hier, was passiert, wenn ein Spieler einen Gegenstand auf dieses Bild anwendet.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        if (model.clue.itemInteractions.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text('Noch keine Interaktionen definiert.'),
          )),
        ...model.clue.itemInteractions.map((interaction) {
          final item = allItems.firstWhere((i) => i.id == interaction.itemId, orElse: () => const Item(id: '?', name: 'Unbekannt', thumbnailPath: '', contentType: ItemContentType.text, content: ''));
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: const Icon(Icons.touch_app_outlined),
              title: Text('Wenn benutzt: "${item.name}"'),
              subtitle: Text('Neuer Inhalt: ${interaction.successContent.split('/').last}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_note_outlined),
                    onPressed: () => onEditItemInteraction(interaction),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => onRemoveItemInteraction(interaction),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Interaktion hinzufügen'),
            onPressed: onAddItemInteraction,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
      ),
    );
  }
}