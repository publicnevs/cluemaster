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
  final TextEditingController hint1Controller;
  final TextEditingController hint2Controller;
  final TextEditingController solutionController;
  

  const ClueLogicSection({
    super.key,
    required this.model,
    required this.allItems,
    required this.onAddItemInteraction,
    required this.onEditItemInteraction,
    required this.onRemoveItemInteraction,
    required this.hint1Controller,
    required this.hint2Controller,
    required this.solutionController,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildHelpSectionEditor(context, model), // Add help section here
        _buildItemManagementSection(context),
        const Divider(height: 40, thickness: 1),
        _buildItemInteractionsSection(context),
        const Divider(height: 40, thickness: 1),
        _buildSectionHeader(context, 'Finale Station'),
        CheckboxListTile(
          title: const Text('Dies ist die finale Station der Mission'),
          value: model.clue.isFinalClue,
          onChanged: (value) {
            model.updateLogicData({'isFinalClue': value ?? false});
          },
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        const Divider(height: 40, thickness: 1),
        _buildSectionHeader(context, 'Notizbuch-Eintrag'),
        TextFormField(
          initialValue: model.clue.notebookEntry,
          decoration: const InputDecoration(
            labelText: 'Text für das Notizbuch (optional)',
            hintText: 'Dieser Text wird dem Notizbuch des Spielers hinzugefügt, nachdem die Station gelöst wurde.',
          ),
          minLines: 3,
          maxLines: 5,
          onChanged: (value) {
            model.updateLogicData({'notebookEntry': value});
          },
        ),
      ],
    );
  }

  Widget _buildItemManagementSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Itemmanagement'),
        Text(
          'Lege fest, ob Spieler bei Betreten der Station Items erhalten oder verlieren.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(context, 'Belohnungen', size: 18),
        
        _buildRewardList(context),
        const SizedBox(height: 24),
        _buildSectionHeader(context, 'Items entfernen', size: 18),
        _buildItemsToRemoveList(context),
      ],
    );
  }

  

  Widget _buildRewardList(BuildContext context) {
    return Column(
      children: [
        ...model.clue.rewards.asMap().entries.map((entry) {
          int index = entry.key;
          Reward reward = entry.value;
          final item = allItems.firstWhere((i) => i.id == reward.itemId, orElse: () => const Item(id: '?', name: 'Unbekannt', thumbnailPath: '', contentType: ItemContentType.text, content: ''));
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: const Icon(Icons.card_giftcard),
              title: Text(item.name, overflow: TextOverflow.ellipsis, maxLines: 1, style: const TextStyle(fontSize: 12)),
              subtitle: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<RewardType>(
                      value: reward.rewardType,
                      items: const [
                        DropdownMenuItem(value: RewardType.all, child: Text('Nach Rätsel')),
                        DropdownMenuItem(value: RewardType.auto, child: Text('Bei Ankunft')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          final updatedRewards = List<Reward>.from(model.clue.rewards);
                          updatedRewards[index] = Reward(
                            itemId: reward.itemId,
                            quantity: reward.quantity,
                            rewardType: value,
                          );
                          model.updateLogicData({'rewards': updatedRewards});
                        }
                      },
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                        labelText: 'Art',
                      ),
                    ),
                  ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () {
                  final updatedRewards = List<Reward>.from(model.clue.rewards)..removeAt(index);
                  model.updateLogicData({'rewards': updatedRewards});
                },
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Belohnung hinzufügen'),
          onPressed: () async {
            final selectedItemId = await _showItemPicker(context);
            if (selectedItemId != null) {
              final updatedRewards = List<Reward>.from(model.clue.rewards)..add(Reward(itemId: selectedItemId));
              model.updateLogicData({'rewards': updatedRewards});
            }
          },
        ),
      ],
    );
  }

  Widget _buildItemsToRemoveList(BuildContext context) {
    return Column(
      children: [
        ...model.clue.itemsToRemove.map((itemId) {
          final item = allItems.firstWhere((i) => i.id == itemId, orElse: () => const Item(id: '?', name: 'Unbekannt', thumbnailPath: '', contentType: ItemContentType.text, content: ''));
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: const Icon(Icons.remove_circle_outline, color: Colors.orange),
              title: Text(item.name),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () {
                  final updatedItems = List<String>.from(model.clue.itemsToRemove)..remove(itemId);
                  model.updateLogicData({'itemsToRemove': updatedItems});
                },
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Item zum Entfernen wählen'),
          onPressed: () async {
            final selectedItemId = await _showItemPicker(context);
            if (selectedItemId != null && !model.clue.itemsToRemove.contains(selectedItemId)) {
              final updatedItems = List<String>.from(model.clue.itemsToRemove)..add(selectedItemId);
              model.updateLogicData({'itemsToRemove': updatedItems});
            }
          },
        ),
      ],
    );
  }

  Future<String?> _showItemPicker(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Item auswählen'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: allItems.length,
              itemBuilder: (context, index) {
                final item = allItems[index];
                return ListTile(
                  title: Text(item.name),
                  onTap: () => Navigator.of(context).pop(item.id),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Abbrechen'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildItemInteractionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Neue Interaktionen'),
        Text(
          'Definiere, was passiert, wenn ein Spieler einen Gegenstand an dieser Station benutzt.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        if (model.clue.itemInteractions.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Text('Keine Interaktionen definiert.'),
            ),
          )
        else
          ...model.clue.itemInteractions.map((interaction) {
            final item = allItems.firstWhere(
              (i) => i.id == interaction.itemId,
              orElse: () => const Item(id: '?', name: 'Unbekannt', thumbnailPath: '', contentType: ItemContentType.text, content: ''),
            );
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Wenn: "${item.name}" benutzt wird',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Bearbeiten',
                              icon: const Icon(Icons.edit_note_outlined, color: Colors.blueAccent),
                              onPressed: () => onEditItemInteraction(interaction),
                            ),
                            IconButton(
                              tooltip: 'Löschen',
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => onRemoveItemInteraction(interaction),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _buildInteractionDetailRow(
                      context,
                      icon: Icons.arrow_downward,
                      color: Colors.green,
                      label: 'Dann:',
                      content: 'Neuer Inhalt: ${interaction.successContent.split('/').last}',
                    ),
                    if (interaction.successDescription != null && interaction.successDescription!.isNotEmpty)
                      _buildInteractionDetailRow(
                        context,
                        icon: Icons.description_outlined,
                        color: Colors.grey,
                        label: 'Beschreibung:',
                        content: '"${interaction.successDescription!}"',
                      ),
                    if (interaction.failureMessage != null && interaction.failureMessage!.isNotEmpty)
                      _buildInteractionDetailRow(
                        context,
                        icon: Icons.cancel_outlined,
                        color: Colors.orange,
                        label: 'Sonst:',
                        content: '"${interaction.failureMessage!}"',
                      ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Interaktion hinzufügen'),
            onPressed: onAddItemInteraction,
          ),
        ),
      ],
    );
  }

  Widget _buildInteractionDetailRow(BuildContext context, {required IconData icon, required Color color, required String label, required String content}) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0, left: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              content,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, {double size = 20}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: size),
      ),
    );
  }

  Widget _buildHelpSectionEditor(BuildContext context, ClueEditorModel model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gestaffelte Hilfe (optional)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        TextFormField(
          controller: hint1Controller,
          decoration: const InputDecoration(
            labelText: 'Hinweis 1',
            hintText: 'Erster kleiner Tipp für den Spieler.',
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: hint2Controller,
          decoration: const InputDecoration(
            labelText: 'Hinweis 2',
            hintText: 'Ein konkreterer Tipp, der mehr verrät.',
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: solutionController,
          decoration: const InputDecoration(
            labelText: 'Lösung',
            hintText: 'Die direkte Lösung des Rätsels.',
          ),
          maxLines: 2,
        ),
        const Divider(height: 40, thickness: 1),
      ],
    );
  }
}
