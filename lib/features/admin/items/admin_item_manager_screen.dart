// lib/features/admin/items/admin_item_manager_screen.dart

import 'package:flutter/material.dart';
import 'dart:io';
import '../../../data/models/hunt.dart';
import '../../../data/models/item.dart';
import '../../../data/repositories/hunt_repository.dart';
import '../admin_item_editor_screen.dart';
import 'package:clue_master/features/admin/items/admin_item_detail_view.dart';

class AdminItemManagerScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminItemManagerScreen({super.key, required this.hunt});

  @override
  State<AdminItemManagerScreen> createState() => _AdminItemManagerScreenState();
}

class _AdminItemManagerScreenState extends State<AdminItemManagerScreen> {
  final _huntRepository = HuntRepository();
  late Map<String, Item> _items;
  List<Item> _globalItems = [];
  bool _isLoading = true;
  late Set<String> _selectedStartingItemIds; // NEU

  @override
  void initState() {
    super.initState();
    _items = Map.from(widget.hunt.items);
    _selectedStartingItemIds = Set<String>.from(widget.hunt.startingItemIds); // NEU
    _loadGlobalItems();
  }

  Future<void> _loadGlobalItems() async {
    setState(() => _isLoading = true);
    final globalItems = await _huntRepository.loadGlobalItems();
    if (mounted) {
      setState(() {
        _globalItems = globalItems;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveChanges() async {
    final allHunts = await _huntRepository.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == widget.hunt.name);
    if (index != -1) {
      // Hunt-Objekt mit neuen Items erstellen
      final updatedHunt = Hunt(
        name: widget.hunt.name,
        clues: widget.hunt.clues,
        briefingText: widget.hunt.briefingText,
        briefingImageUrl: widget.hunt.briefingImageUrl,
        targetTimeInMinutes: widget.hunt.targetTimeInMinutes,
        items: _items, // Aktualisierte Items
        startingItemIds: _selectedStartingItemIds.toList(),
        geofenceTriggers: widget.hunt.geofenceTriggers,
        clueOrder: widget.hunt.clueOrder,
        primaryColorHex: widget.hunt.primaryColorHex,
        fontFamily: widget.hunt.fontFamily,
        allowRiddleSkips: widget.hunt.allowRiddleSkips,
      );
      
      allHunts[index] = updatedHunt;
      await _huntRepository.saveHunts(allHunts);
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Änderungen gespeichert.'),
          duration: Duration(seconds: 1)
        ),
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
        content: Text(
          'Item "${item.name}" wirklich löschen? Es wird auch aus allen Hinweisen entfernt, die es als Belohnung oder Bedingung nutzen.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen')
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('LÖSCHEN'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _items.remove(item.id);
      });
      await _saveChanges();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
      body: Column(
        children: [
          _buildStartingItemsSection(), // <-- Add this here
          // Global Items Section
          if (_globalItems.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue.withAlpha(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Globale Werkzeuge (in allen Missionen verfügbar):',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 60,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _globalItems.length,
                      itemBuilder: (context, index) {
                        final item = _globalItems[index];
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: Chip(
                            avatar: Icon(
                              item.itemCategory == ItemCategory.INTERACTIVE
                                  ? Icons.construction
                                  : Icons.info_outline,
                              size: 16,
                            ),
                            label: Text(item.name),
                            backgroundColor: Colors.blue.withAlpha(51),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
          ],
          
          // Mission-specific Items
          Expanded(
            child: _items.isEmpty
                ? const Center(
                    child: Text(
                      'Noch keine missionsspezifischen Items erstellt.\nTippe auf das "+", um dein erstes Item anzulegen.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    itemCount: sortedItems.length,
                    itemBuilder: (context, index) {
                      final item = sortedItems[index];
                      return ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdminItemDetailView(item: item),
                            ),
                          );
                        },
                        leading: SizedBox(
                          width: 40,
                          height: 40,
                          child: _buildItemThumbnailWidget(item),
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
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent
                              ),
                              tooltip: 'Löschen',
                              onPressed: () => _deleteItem(item),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  IconData _getItemIcon(Item item) {
    switch (item.itemCategory) {
      case ItemCategory.INTERACTIVE:
        return Icons.construction;
      case ItemCategory.INFO:
        return Icons.info_outline;
      case ItemCategory.REGULAR:
        return Icons.inventory_2_outlined;
    }
  }

  Color _getItemColor(Item item) {
    switch (item.itemCategory) {
      case ItemCategory.INTERACTIVE:
        return Colors.orange.shade300;
      case ItemCategory.INFO:
        return Colors.green.shade300;
      case ItemCategory.REGULAR:
        return Colors.white70;
    }
  }

  Widget _buildItemThumbnailWidget(Item item) {
    if (item.thumbnailPath.startsWith('ICON:')) {
      final iconName = item.thumbnailPath.replaceFirst('ICON:', '');
      IconData iconData;
      switch (iconName) {
        case 'highlight':
          iconData = Icons.highlight;
          break;
        case 'password':
          iconData = Icons.password;
          break;
        default:
          iconData = Icons.construction;
      }
      return Icon(iconData, size: 40, color: _getItemColor(item));
    } else if (item.thumbnailPath.isNotEmpty) {
      // Check if it's a file path or asset path
      if (item.thumbnailPath.startsWith('file://')) {
        return Image.file(File(item.thumbnailPath.replaceFirst('file://', '')), width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 40, color: Colors.redAccent));
      } else {
        return Image.asset(item.thumbnailPath, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 40, color: Colors.redAccent));
      }
    } else {
      return Icon(_getItemIcon(item), size: 40, color: _getItemColor(item));
    }
  }

  Widget _buildStartingItemsSection() {
    // Combine mission-specific and global items for display
    final allDisplayItems = <Item>[];
    allDisplayItems.addAll(_items.values); // Mission-specific items
    allDisplayItems.addAll(_globalItems); // Global items

    // Sort for consistent display
    allDisplayItems.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            'Start-Items für diese Mission:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        if (allDisplayItems.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('Keine Items verfügbar, um sie als Start-Items zu markieren.'),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(), // Important for nested ListView
            itemCount: allDisplayItems.length,
            itemBuilder: (context, index) {
              final item = allDisplayItems[index];
              final isSelected = _selectedStartingItemIds.contains(item.id);
              return CheckboxListTile(
                title: Text(item.name),
                subtitle: Text(item.itemCategory == ItemCategory.REGULAR ? 'Missions-Item' : 'Globales Item'),
                value: isSelected,
                onChanged: (bool? selected) {
                  setState(() {
                    if (selected != null && selected) {
                      _selectedStartingItemIds.add(item.id);
                    } else {
                      _selectedStartingItemIds.remove(item.id);
                    }
                  });
                  _saveChanges(); // Save changes immediately
                },
              );
            },
          ),
        const Divider(height: 24), // Separator
      ],
    );
  }
}