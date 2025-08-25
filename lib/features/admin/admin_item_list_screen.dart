// lib/features/admin/admin_item_list_screen.dart

import 'package:flutter/material.dart';
import '../../data/models/hunt.dart';
import '../../data/models/item.dart';
import '../../data/repositories/hunt_repository.dart';
import 'admin_item_editor_screen.dart';

class AdminItemListScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminItemListScreen({super.key, required this.hunt});

  @override
  State<AdminItemListScreen> createState() => _AdminItemListScreenState();
}

class _AdminItemListScreenState extends State<AdminItemListScreen> {
  final _huntRepository = HuntRepository();
  late Map<String, Item> _items;

  @override
  void initState() {
    super.initState();
    _items = Map.from(widget.hunt.items);
  }

  Future<void> _saveChanges() async {
    final allHunts = await _huntRepository.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == widget.hunt.name);
    if (index != -1) {
      allHunts[index].items = _items;
      await _huntRepository.saveHunts(allHunts);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Änderungen gespeichert.'), duration: Duration(seconds: 1)),
      );
    }
  }

  Future<void> _openItemEditor({Item? existingItem}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminItemEditorScreen(
          existingItem: existingItem,
          existingItemIds: _items.keys.toList(),
          onSave: (newItem) {
            setState(() {
              if (existingItem != null && existingItem.id != newItem.id) {
                _items.remove(existingItem.id);
              }
              _items[newItem.id] = newItem;
            });
            _saveChanges();
          },
        ),
      ),
    );
  }
  
  Future<void> _deleteItem(Item item) async {
     final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text('Item "${item.name}" wirklich löschen? Es wird auch aus allen Hinweisen entfernt, die es als Belohnung oder Bedingung nutzen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('LÖSCHEN')),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _items.remove(item.id);
      });
      // TODO: Später hier die Logik ergänzen, um die Item-ID aus allen Clues zu entfernen.
      await _saveChanges();
    }
  }

  IconData _getIconForItem(String itemId) {
    switch (itemId.toLowerCase()) {
      case 'taschenlampe':
        return Icons.flashlight_on;
      case 'caesars_chiffre': // Assuming this is the ID for Caesar cipher
        return Icons.vpn_key_outlined;
      case 'morsealphabet': // Assuming this is the ID for Morse alphabet
        return Icons.message;
      default:
        return Icons.inventory_2_outlined; // General item icon
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortedItems = _items.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Scaffold(
      appBar: AppBar(
        title: Text('Items für: ${widget.hunt.name}'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Neues Item'),
        onPressed: () => _openItemEditor(),
      ),
      body: _items.isEmpty
          ? const Center(
              child: Text(
                'Noch keine Items erstellt.\nTippe auf das "+", um dein erstes Item anzulegen.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: sortedItems.length,
              itemBuilder: (context, index) {
                final item = sortedItems[index];
                return ListTile(
                  onTap: () => _openItemEditor(existingItem: item), // Add onTap
                  leading: SizedBox( // Use SizedBox to control size of leading widget
                    width: 40, // Match current icon size
                    height: 40,
                    child: (item.thumbnailPath != null && item.thumbnailPath.isNotEmpty)
                        ? Image.asset(item.thumbnailPath, fit: BoxFit.contain) // Display image if path exists
                        : Icon( // Otherwise, display icon based on item ID or default
                              _getIconForItem(item.id),
                              size: 40,
                              color: Colors.white70, // Adjust color as needed
                            ),
                  ),
                  title: Text(item.name),
                  subtitle: Text('ID: ${item.id}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_note),
                        tooltip: 'Bearbeiten',
                        onPressed: () => _openItemEditor(existingItem: item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        tooltip: 'Löschen',
                        onPressed: () => _deleteItem(item),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}