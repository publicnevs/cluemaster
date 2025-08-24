// lib/features/admin/widgets/clue_logic_section.dart

import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';

class ClueLogicSection extends StatefulWidget {
  final Clue initialClue;
  final List<Item> allItems;
  final VoidCallback onAddItemInteraction;
  final Function(ItemInteraction) onEditItemInteraction;
  final Function(ItemInteraction) onRemoveItemInteraction;

  const ClueLogicSection({
    super.key,
    required this.initialClue,
    required this.allItems,
    required this.onAddItemInteraction,
    required this.onEditItemInteraction,
    required this.onRemoveItemInteraction,
  });

  @override
  State<ClueLogicSection> createState() => ClueLogicSectionState();
}

class ClueLogicSectionState extends State<ClueLogicSection> {
  late bool _isFinalClue;
  late TextEditingController _nextClueCodeController;
  late bool _autoTriggerNextClue;
  // KORREKTUR: Die Liste ist jetzt öffentlich (kein Unterstrich)
  late List<ItemInteraction> itemInteractions;

  @override
  void initState() {
    super.initState();
    final clue = widget.initialClue;
    _isFinalClue = clue.isFinalClue;
    _nextClueCodeController = TextEditingController(text: clue.nextClueCode ?? '');
    _autoTriggerNextClue = clue.autoTriggerNextClue;
    // KORREKTUR: Zuweisung zur öffentlichen Variable
    itemInteractions = List<ItemInteraction>.from(clue.itemInteractions);
  }

  @override
  void dispose() {
    _nextClueCodeController.dispose();
    super.dispose();
  }

  Map<String, dynamic> getUpdatedData() {
    return {
      'isFinalClue': _isFinalClue,
      'nextClueCode': _nextClueCodeController.text.trim(),
      'autoTriggerNextClue': _autoTriggerNextClue,
      // KORREKTUR: Zugriff auf die öffentliche Variable
      'itemInteractions': itemInteractions,
    };
  }

  void updateItemInteractions(List<ItemInteraction> interactions) {
    setState(() {
      // KORREKTUR: Aktualisiert die öffentliche Variable
      itemInteractions = interactions;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader(context, 'Nächster Schritt'),
        CheckboxListTile(
          title: const Text('Dies ist die finale Station der Mission'),
          value: _isFinalClue,
          onChanged: (value) => setState(() => _isFinalClue = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        if (!_isFinalClue && widget.initialClue.riddleType != RiddleType.DECISION) ...[
          TextFormField(
            controller: _nextClueCodeController,
            decoration: const InputDecoration(
              labelText: 'Code für nächste Station (optional)',
              hintText: 'z.B. ADLER3',
            ),
          ),
          CheckboxListTile(
            title: const Text('Nächste Station automatisch starten'),
            value: _autoTriggerNextClue,
            onChanged: (value) => setState(() => _autoTriggerNextClue = value ?? true),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ],
        const Divider(height: 40, thickness: 1),
        _buildItemInteractionsSection(context),
      ],
    );
  }

  Widget _buildItemInteractionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Interaktive Gegenstände (Optional)'),
        Text(
          'Definiere hier, was passiert, wenn ein Spieler einen Gegenstand auf dieses Bild anwendet.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        // KORREKTUR: Greift auf die öffentliche Variable zu
        if (itemInteractions.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text('Noch keine Interaktionen definiert.'),
          )),
        // KORREKTUR: Greift auf die öffentliche Variable zu
        ...itemInteractions.map((interaction) {
          final item = widget.allItems.firstWhere((i) => i.id == interaction.itemId, orElse: () => const Item(id: '?', name: 'Unbekannt', thumbnailPath: '', contentType: ItemContentType.text, content: ''));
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
                    onPressed: () => widget.onEditItemInteraction(interaction),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => widget.onRemoveItemInteraction(interaction),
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
            onPressed: widget.onAddItemInteraction,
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