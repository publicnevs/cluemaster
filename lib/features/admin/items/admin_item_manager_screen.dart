import 'package:flutter/material.dart';
import 'dart:io';
import '../../../data/models/hunt.dart';
import '../../../data/models/item.dart';
import '../../../data/repositories/hunt_repository.dart';
import '../admin_item_editor_screen.dart';

class AdminItemManagerScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminItemManagerScreen({super.key, required this.hunt});

  @override
  State<AdminItemManagerScreen> createState() => _AdminItemManagerScreenState();
}

class _AdminItemManagerScreenState extends State<AdminItemManagerScreen> {
  final _huntRepository = HuntRepository();
  late Map<String, Item> _huntItems;
  List<Item> _globalItems = [];
  bool _isLoading = true;
  late Set<String> _selectedStartingItemIds;

  @override
  void initState() {
    super.initState();
    _huntItems = Map.from(widget.hunt.items);
    _selectedStartingItemIds = Set<String>.from(widget.hunt.startingItemIds);
    
    // If no start items are configured, set defaults
    if (_selectedStartingItemIds.isEmpty) {
      _selectedStartingItemIds.add('tool_flashlight');
      _selectedStartingItemIds.add('tool_caesar_cipher');
    }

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
      final originalHunt = allHunts[index];
      final updatedHunt = Hunt(
        name: originalHunt.name,
        clues: originalHunt.clues,
        briefingText: originalHunt.briefingText,
        briefingImageUrl: originalHunt.briefingImageUrl,
        targetTimeInMinutes: originalHunt.targetTimeInMinutes,
        items: _huntItems,
        startingItemIds: _selectedStartingItemIds.toList(),
        geofenceTriggers: originalHunt.geofenceTriggers,
        clueOrder: originalHunt.clueOrder,
        primaryColorHex: originalHunt.primaryColorHex,
        fontFamily: originalHunt.fontFamily,
        allowRiddleSkips: originalHunt.allowRiddleSkips,
      );
      allHunts[index] = updatedHunt;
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
          existingItemIds: _huntItems.keys.toList(),
          onSave: (newItem) {
            setState(() {
              if (existingItem != null && existingItem.id != newItem.id) {
                _huntItems.remove(existingItem.id);
              }
              _huntItems[newItem.id] = newItem;
            });
            _saveChanges();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final sortedGlobalItems = _globalItems..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final sortedHuntItems = _huntItems.values.toList()..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Scaffold(
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 80.0),
        itemCount: sortedGlobalItems.length + sortedHuntItems.length,
        separatorBuilder: (context, index) {
          if (index == sortedGlobalItems.length - 1) {
            return const Column(
              children: [
                SizedBox(height: 8),
                Divider(thickness: 2),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text('Missions-spezifische Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.amber)),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
        itemBuilder: (context, index) {
          late final Item item;
          bool isGlobal = index < sortedGlobalItems.length;
          if (isGlobal) {
            item = sortedGlobalItems[index];
          } else {
            item = sortedHuntItems[index - sortedGlobalItems.length];
          }

          return ListTile(
            leading: _buildItemThumbnailWidget(item, size: 40),
            title: Text(item.name),
            subtitle: Text(isGlobal ? 'Globales Item' : 'Missions-Item'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Bearbeiten',
                  onPressed: () => _openItemEditor(existingItem: item),
                ),
                Checkbox(
                  value: _selectedStartingItemIds.contains(item.id),
                  onChanged: (bool? selected) {
                    setState(() {
                      if (selected == true) {
                        _selectedStartingItemIds.add(item.id);
                      } else {
                        _selectedStartingItemIds.remove(item.id);
                      }
                    });
                    _saveChanges();
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Neues Missions-Item'),
        onPressed: () => _openItemEditor(),
      ),
    );
  }

  Widget _buildItemThumbnailWidget(Item item, {double size = 40}) {
     if (item.thumbnailPath.startsWith('ICON:')) {
      final iconName = item.thumbnailPath.replaceFirst('ICON:', '');
      IconData iconData;
      switch (iconName) {
        case 'highlight': iconData = Icons.highlight; break;
        case 'password': iconData = Icons.password; break;
        default: iconData = Icons.construction;
      }
      return Icon(iconData, size: size, color: Colors.amber[200]);
    } else if (item.thumbnailPath.isNotEmpty) {
      if (item.thumbnailPath.startsWith('file://')) {
        return Image.file(File(item.thumbnailPath.replaceFirst('file://', '')), width: size, height: size, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image, size: size, color: Colors.redAccent));
      } else {
        return Image.asset(item.thumbnailPath, width: size, height: size, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image, size: size, color: Colors.redAccent));
      }
    } else {
       IconData iconData;
        switch (item.itemCategory) {
          case ItemCategory.INTERACTIVE: iconData = Icons.construction; break;
          case ItemCategory.INFO: iconData = Icons.info_outline; break;
          case ItemCategory.REGULAR: iconData = Icons.inventory_2_outlined; break;
        }
      return Icon(iconData, size: size, color: Colors.white70);
    }
  }
}