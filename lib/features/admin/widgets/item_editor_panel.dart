import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/item.dart';
import '../../../data/models/hunt.dart';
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
  final _imagePicker = ImagePicker();
  final _uuid = const Uuid();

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

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final huntProvider = context.read<HuntProvider>();
      final currentItems = Map<String, Item>.from(huntProvider.hunt.items);

      // Falls die ID geändert wurde, entferne den alten Eintrag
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          TextFormField(
            controller: _idController,
            decoration: const InputDecoration(labelText: 'Eindeutige ID'),
            onChanged: (_) => _saveItem(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Anzeigename'),
            onChanged: (_) => _saveItem(),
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
                  _saveItem();
                });
              }
            },
            decoration: const InputDecoration(labelText: 'Typ des Inhalts'),
          ),
          const SizedBox(height: 16),
          // Hier könnten je nach Typ unterschiedliche Felder angezeigt werden
          // Fürs Erste ein einfaches Textfeld für den Content-Pfad/Text
          TextFormField(
            controller: _contentController,
            decoration: InputDecoration(labelText: 'Inhalt (Dateipfad oder Text)'),
            onChanged: (_) => _saveItem(),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Beschreibung (Flavor Text)'),
            onChanged: (_) => _saveItem(),
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _examineTextController,
            decoration: const InputDecoration(labelText: '"Untersuchen"-Text (optionaler Hinweis)'),
            onChanged: (_) => _saveItem(),
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}