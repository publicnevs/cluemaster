// lib/features/admin/widgets/clue_logic_section.dart

// lib/features/admin/widgets/clue_logic_section.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      ],
    );
  }

  Widget _buildItemManagementSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Item-Management bei Ankunft'),
        Text(
          'Lege fest, ob Spieler bei Betreten der Station Items erhalten oder verlieren.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(context, 'Belohnungen', size: 18),
        _buildRewardTypeDropdown(),
        const SizedBox(height: 8),
        _buildRewardList(context),
        const SizedBox(height: 24),
        _buildSectionHeader(context, 'Items entfernen', size: 18),
        _buildItemsToRemoveList(context),
      ],
    );
  }

  Widget _buildRewardTypeDropdown() {
    return DropdownButtonFormField<RewardType>(
      value: model.clue.rewardType,
      items: const [
        DropdownMenuItem(value: RewardType.ALL, child: Text('Alle Belohnungen nach Rätsel')),
        DropdownMenuItem(value: RewardType.AUTO, child: Text('Belohnungen bei Ankunft')),
        DropdownMenuItem(value: RewardType.CHOICE, child: Text('Spieler wählt Belohnung')),
      ],
      onChanged: (value) {
        if (value != null) {
          model.updateLogicData({'rewardType': value});
        }
      },
      decoration: const InputDecoration(
        labelText: 'Vergabe-Art',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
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
              title: Text(item.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 60,
                    child: TextFormField(
                      initialValue: reward.quantity.toString(),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        isDense: true,
                        prefixText: 'x ',
                      ),
                      onChanged: (value) {
                        final quantity = int.tryParse(value) ?? 1;
                        final updatedRewards = List<Reward>.from(model.clue.rewards);
                        updatedRewards[index] = Reward(itemId: reward.itemId, quantity: quantity);
                        model.updateLogicData({'rewards': updatedRewards});
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () {
                      final updatedRewards = List<Reward>.from(model.clue.rewards)..removeAt(index);
                      model.updateLogicData({'rewards': updatedRewards});
                    },
                  ),
                ],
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
        _buildSectionHeader(context, 'Interaktions-Items (bei Rätsel)'),
        Text(
          'Definiere hier, was passiert, wenn ein Spieler einen Gegenstand während eines Rätsels anwendet.',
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

  Widget _buildSectionHeader(BuildContext context, String title, {double size = 20}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: size),
      ),
    );
  }
}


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
      ],
    );
  }

  Widget _buildItemInteractionsSection(BuildContext context) {
    // Diese Methode bleibt unverändert
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Interaktions Items'),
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