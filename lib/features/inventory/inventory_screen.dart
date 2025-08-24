// lib/features/inventory/inventory_screen.dart

import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/models/item.dart';
import '../../data/models/hunt.dart';
import 'item_detail_screen.dart';

// WICHTIG: In ein StatefulWidget umgewandelt, um Daten laden zu können.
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
  
  // Speichert ALLE Items (lokal + global)
  Map<String, Item> _allCollectableItems = {}; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllItems();
  }

  // KORREKTUR: Diese Methode lädt jetzt BEIDE Item-Listen und kombiniert sie.
  Future<void> _loadAllItems() async {
    setState(() => _isLoading = true);

    // 1. Lade die globalen Items
    final globalItems = await _clueService.loadGlobalItems();
    
    // 2. Nimm die Items aus der aktuellen Mission
    final huntItems = widget.hunt.items;

    // 3. Kombiniere beide Listen in einer Map.
    // Die Map verhindert Duplikate, falls eine ID in beiden Listen vorkommen sollte.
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

    // ============================================================
    // ÄNDERUNG 1: Verbesserte Sortierung
    // ============================================================
    collectedItems.sort((a, b) {
      // Interaktive Items kommen immer zuerst
      if (a.itemCategory == ItemCategory.INTERACTIVE && b.itemCategory != ItemCategory.INTERACTIVE) {
        return -1; // a kommt vor b
      }
      if (b.itemCategory == ItemCategory.INTERACTIVE && a.itemCategory != ItemCategory.INTERACTIVE) {
        return 1; // b kommt vor a
      }
      // Ansonsten alphabetisch nach Namen sortieren
      return a.name.compareTo(b.name);
    });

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
                  // ============================================================
                  // ÄNDERUNG 2: Bild statt Icon anzeigen
                  // ============================================================
                  // Image.asset kann direkt mit dem thumbnailPath umgehen.
                  // Wenn kein Bild definiert ist, wird automatisch der
                  // placeholder aus dem ImageAssetService geladen.
                  child: Image.asset(
                    item.thumbnailPath,
                    fit: BoxFit.contain,
                    // Fallback, falls das Bild nicht geladen werden kann
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image_outlined, size: 40);
                    },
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
}///