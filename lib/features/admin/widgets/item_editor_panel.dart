import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/item.dart';
import '../../../data/models/hunt.dart';
import '../state/desktop_editor_provider.dart';
import '../state/hunt_provider.dart';

class ItemEditorPanel extends StatefulWidget {
  final Item item;
  final Hunt hunt;

  const ItemEditorPanel({
    super.key,
    required this.item,
    required this.hunt,
  });

  @override
  State<ItemEditorPanel> createState() => _ItemEditorPanelState();
}

class _ItemEditorPanelState extends State<ItemEditorPanel> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _idController;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _examineTextController;
  late TextEditingController _contentController;
  late ItemContentType _selectedContentType;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void didUpdateWidget(covariant ItemEditorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.id != oldWidget.item.id) {
      _initializeControllers();
    }
  }

  void _initializeControllers() {
    final item = widget.item;
    _idController = TextEditingController(text: item.id);
    _nameController = TextEditingController(text: item.name);
    _descriptionController = TextEditingController(text: item.description ?? '');
    _examineTextController = TextEditingController(text: item.examineText ?? '');
    _contentController = TextEditingController(text: item.content);
    _selectedContentType = item.contentType;
    setState(() {});
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _examineTextController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      final huntProvider = context.read<HuntProvider>();
      final currentItems = Map<String, Item>.from(huntProvider.hunt.items);

      // If the ID was changed, remove the old entry
      if (widget.item.id != _idController.text.trim()) {
        currentItems.remove(widget.item.id);
      }

      final newItem = Item(
        id: _idController.text.trim(),
        name: _nameController.text.trim(),
        thumbnailPath: _selectedContentType == ItemContentType.image && _contentController.text.isNotEmpty
            ? _contentController.text.trim()
            : 'assets/items/placeholder.png',
        contentType: _selectedContentType,
        content: _contentController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        examineText: _examineTextController.text.trim().isEmpty ? null : _examineTextController.text.trim(),
      );

      currentItems[newItem.id] = newItem;
      huntProvider.updateHuntItems(currentItems, huntProvider.hunt.startingItemIds);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item gespeichert!'), backgroundColor: Colors.green),
      );
    }
  }
  
  void _discardChanges() {
    _initializeControllers();
  }

  Future<void> _deleteItem() async {
     final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Item löschen?'),
        content: Text('Möchtest du das Item "${widget.item.name}" wirklich endgültig löschen? Es wird aus allen Belohnungen und Bedingungen entfernt.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Abbrechen')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Löschen', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final huntProvider = context.read<HuntProvider>();
      final desktopProvider = context.read<DesktopEditorProvider>();
      desktopProvider.deleteSelectedItem(huntProvider);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(
        title: Text('Item: ${_nameController.text}'),
        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: 'Löschen',
            onPressed: _deleteItem,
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
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Anzeigename'),
            ),
            const Divider(height: 40),
            Text('Inhalt & Aussehen', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            DropdownButtonFormField<ItemContentType>(
              value: _selectedContentType,
              items: const [
                DropdownMenuItem(value: ItemContentType.image, child: Text('Bild')),
                DropdownMenuItem(value: ItemContentType.audio, child: Text('Audio')),
                DropdownMenuItem(value: ItemContentType.video, child: Text('Video')),
                DropdownMenuItem(value: ItemContentType.text, child: Text('Text')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedContentType = value;
                    _contentController.clear();
                  });
                }
              },
              decoration: const InputDecoration(labelText: 'Typ des Inhalts'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Inhalt (Dateipfad oder Text)'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Beschreibung (Flavor Text)'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _examineTextController,
              decoration: const InputDecoration(labelText: '"Untersuchen"-Text (optionaler Hinweis)'),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

