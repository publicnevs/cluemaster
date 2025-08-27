// lib/features/inventory/inventory_screen.dart

import 'package:flutter/material.dart';
import 'dart:io';
import '../../data/models/hunt_progress.dart';
import '../../data/models/item.dart';
import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import 'item_detail_screen.dart';
import 'package:clue_master/features/shared/widgets/flashlight_widget.dart';
import 'package:clue_master/features/shared/widgets/caesar_cipher_widget.dart';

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
  
  
  Map<String, Item> _allCollectableItems = {}; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllItems();
  }

  Future<void> _loadAllItems() async {
    setState(() => _isLoading = true);

    final huntItems = widget.hunt.items;

    final allItemsMap = Map<String, Item>.from(huntItems);
    for (var dItem in HuntRepository.defaultGlobalItems) {
      allItemsMap.putIfAbsent(dItem.id, () => dItem);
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

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inventar')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (collectedItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Inventar (${collectedItems.length})')),
        body: _buildEmptyState(),
      );
    }
//
    // Items nach Kategorien sortieren
    final Map<ItemCategory, List<Item>> categorizedItems = {
      ItemCategory.INTERACTIVE: [],
      ItemCategory.INFO: [],
      ItemCategory.REGULAR: [],
    };

    for (var item in collectedItems) {
      categorizedItems[item.itemCategory]!.add(item);
    }

    // Innerhalb jeder Kategorie alphabetisch sortieren
    categorizedItems.forEach((category, items) {
      items.sort((a, b) => a.name.compareTo(b.name));
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Inventar (${collectedItems.length})'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // === INTERAKTIVE WERKZEUGE ===
          if (categorizedItems[ItemCategory.INTERACTIVE]!.isNotEmpty) ...[
            _buildCategoryHeader('🛠️ Werkzeuge', categorizedItems[ItemCategory.INTERACTIVE]!.length),
            const SizedBox(height: 8),
            _buildItemGrid(categorizedItems[ItemCategory.INTERACTIVE]!, Colors.orange.shade300),
            const SizedBox(height: 24),
          ],

          // === NACHSCHLAGEWERKE ===
          if (categorizedItems[ItemCategory.INFO]!.isNotEmpty) ...[
            _buildCategoryHeader('📖 Nachschlagewerke', categorizedItems[ItemCategory.INFO]!.length),
            const SizedBox(height: 8),
            _buildItemGrid(categorizedItems[ItemCategory.INFO]!, Colors.green.shade300),
            const SizedBox(height: 24),
          ],

          // === FUNDSTÜCKE & HINWEISE ===
          if (categorizedItems[ItemCategory.REGULAR]!.isNotEmpty) ...[
            _buildCategoryHeader('💡 Fundstücke & Hinweise', categorizedItems[ItemCategory.REGULAR]!.length),
            const SizedBox(height: 8),
            _buildItemGrid(categorizedItems[ItemCategory.REGULAR]!, Colors.amber.shade200),
          ],
        ],
      ),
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

  Widget _buildCategoryHeader(String title, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemGrid(List<Item> items, Color accentColor) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildItemTile(context, item, accentColor);
      },
    );
  }

  Widget _buildItemTile(BuildContext context, Item item, Color accentColor) {
    return GestureDetector(
      onTap: () {
        if (item.id == 'tool_flashlight') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: Text(item.name)),
                body: const FlashlightWidget(),
              ),
            ),
          );
        } else if (item.id == 'tool_caesar_cipher') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: Text(item.name)),
                body: const CaesarCipherWidget(),
              ),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ItemDetailScreen(item: item),
            ),
          );
        }
      },
      child: Card(
        color: Colors.white.withOpacity(0.08),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: accentColor.withOpacity(0.1),
                padding: const EdgeInsets.all(8.0),
                child: _buildItemThumbnail(item, accentColor),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8.0),
              color: Colors.black.withOpacity(0.3),
              child: Text(
                item.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemThumbnail(Item item, Color accentColor) {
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
      return Icon(iconData, size: 40, color: accentColor);
    } else if (item.thumbnailPath.isNotEmpty) {
      // Bild anzeigen
      if (item.thumbnailPath.startsWith('file://')) {
        return Image.file(
          File(item.thumbnailPath.replaceFirst('file://', '')),
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.image_not_supported, size: 40, color: accentColor.withOpacity(0.5));
          },
        );
      } else {
        return Image.asset(
          item.thumbnailPath, 
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.image_not_supported, size: 40, color: accentColor.withOpacity(0.5));
          },
        );
      }
    } else {
      // Dezenter Platzhalter für Items ohne Bild
      return Icon(Icons.category_outlined, size: 40, color: Colors.white38);
    }
  }
}