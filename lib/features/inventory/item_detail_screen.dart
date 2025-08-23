// lib/features/inventory/item_detail_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/models/item.dart';
import '../shared/media_widgets.dart';
import '../shared/widgets/flashlight_widget.dart';
import '../shared/widgets/info_item_widgets.dart';
import '../shared/widgets/caesar_cipher_widget.dart';

class ItemDetailScreen extends StatelessWidget {
  final Item item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: _buildMediaWidgetForItem(item),
            ),
            const SizedBox(height: 24),
            if (item.description != null && item.description!.isNotEmpty) ...[
              _buildSectionHeader(context, 'Beschreibung'),
              const SizedBox(height: 8),
              Text(
                item.description!,
                style: const TextStyle(fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.amber,
            fontFamily: 'SpecialElite',
          ),
    );
  }

  /// Baut das Haupt-Widget für den Item-Inhalt, inklusive der globalen Werkzeuge.
  Widget _buildMediaWidgetForItem(Item item) {
    // 1. Zuerst auf spezielle interaktive Widgets prüfen
    if (item.itemCategory == ItemCategory.INTERACTIVE) {
      switch (item.content) {
        case 'flashlight':
          return const FlashlightWidget();
        case 'caesar_cipher':
          return const CaesarCipherWidget();
        default:
          return Text('Unbekanntes interaktives Widget: ${item.content}');
      }
    }

    // 2. Dann auf spezielle Info-Widgets prüfen
    if (item.id == 'info_morse_alphabet') {
      return const MorseAlphabetWidget();
    }

    // 3. Für ALLE ANDEREN Items (egal ob REGULAR oder INFO/Flavor)
    //    wird der normale Inhalt basierend auf dem contentType angezeigt.
    switch (item.contentType) {
      case ItemContentType.text:
        return Text(item.content,
            style: const TextStyle(fontSize: 18), textAlign: TextAlign.center);

      case ItemContentType.image:
        return item.content.startsWith('file://')
            ? Image.file(File(item.content.replaceFirst('file://', '')))
            : Image.asset(item.content);

      case ItemContentType.audio:
        return AudioPlayerWidget(path: item.content);
        
      case ItemContentType.video:
        return VideoPlayerWidget(path: item.content);
        
      default:
        return Text('Unbekannter Item-Inhaltstyp: ${item.contentType}');
    }
  }
}