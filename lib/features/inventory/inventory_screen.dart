// lib/features/inventory/inventory_screen.dart

import 'package:flutter/material.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/models/item.dart';
import '../../data/models/hunt.dart';
import '../../core/services/clue_service.dart';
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
  final ClueService _clueService = ClueService();
  List<Item> _globalItems = [];
  bool _loadingGlobals = true;

  @override
  void initState() {
    super.initState();
    _loadGlobals();
  }

  Future<void> _loadGlobals() async {
    try {
      final items = await _clueService.loadGlobalItems();
      if (!mounted) return;
      setState(() {
        _globalItems = items;
        _loadingGlobals = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingGlobals = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingGlobals) {
      // FIX: Scaffold darf hier nicht const sein, weil AppBar kein const-Konstruktor ist
      return Scaffold(
        appBar: AppBar(title: const Text('Rucksack / Inventar')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final hunt = widget.hunt;

    // Map: id -> Item (Global + Jagd)
    final globalById = {for (final i in _globalItems) i.id: i};
    final combinedItemsById = <String, Item>{
      ...hunt.items,
      ...globalById,
    };

    // Gesammelte Items aus Progress auflösen
    final collectedItems = widget.huntProgress.collectedItemIds
        .map((id) => combinedItemsById[id])
        .whereType<Item>()
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rucksack / Inventar'),
      ),
      body: collectedItems.isEmpty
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
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    size: 40,
                  ),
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
}
