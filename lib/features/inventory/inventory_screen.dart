// lib/features/inventory/inventory_screen.dart

import 'package:flutter/material.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/models/item.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import 'item_detail_screen.dart';

class InventoryScreen extends StatefulWidget {
  final Hunt hunt;
  final HuntProgress huntProgress;

  const InventoryScreen({
    super.key,
    required this.hunt,
    required this.huntProgress,
  });

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _huntRepository = HuntRepository();
  
  Map<String, Item> _allCollectableItems = {}; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllItems();
  }

  Future<void> _loadAllItems() async {
    setState(() => _isLoading = true);

    final globalItems = await _huntRepository.loadGlobalItems();
    final huntItems = widget.hunt.items;

    final allItemsMap = Map<String, Item>.from(huntItems);
    for (var gItem in globalItems) {
      allItemsMap.putIfAbsent(gItem.id, () => gItem);
    }

    if (mounted) {
      setState(() {
        _allCollectableItems = allItemsMap;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Item> collectedItems = widget.huntProgress.collectedItemIds
        .map((itemId) => _allCollectableItems[itemId])
        .where((item) => item != null)
        .cast<Item>()
        .toList();

    collectedItems.sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rucksack / Inventar'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : collectedItems.isEmpty
              ? _buildEmptyState()
              : _buildItemGrid(context, collectedItems),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.backpack_outlined, size: 80, color: Colors.white38),
            SizedBox(height: 16),
            Text(
              'Dein Rucksack ist noch leer.',
              style: TextStyle(fontSize: 20, color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Finde Gegenstände an Stationen oder auf deinem Weg. Sie könnten bei zukünftigen Rätseln entscheidend sein!',
              style: TextStyle(color: Colors.white54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemGrid(BuildContext context, List<Item> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildItemTile(context, item);
      },
    );
  }

  Widget _buildItemTile(BuildContext context, Item item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ItemDetailScreen(item: item),
          ),
        );
      },
      child: Card(
        color: Colors.white.withOpacity(0.1),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: Colors.black.withOpacity(0.3),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  // *** NEU: Logik zur Anzeige von Bildern oder Icons ***
                  child: _buildItemThumbnail(item),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                item.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // *** NEUE HELFER-METHODE ***
  Widget _buildItemThumbnail(Item item) {
    if (item.thumbnailPath.startsWith('ICON:')) {
      // Zeigt ein Icon an, wenn der Pfad mit "ICON:" beginnt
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
          iconData = Icons.construction; // Fallback-Icon
      }
      return Icon(iconData, size: 40, color: Colors.amber[200]);
    } else if (item.thumbnailPath.isNotEmpty) {
      // Zeigt ein Bild an, wenn ein normaler Pfad vorhanden ist
      return Image.asset(item.thumbnailPath, fit: BoxFit.contain);
    } else {
      // Fallback, falls kein Bild oder Icon definiert ist
      return Icon(Icons.inventory_2_outlined, size: 40, color: Colors.amber[200]);
    }
  }
}
