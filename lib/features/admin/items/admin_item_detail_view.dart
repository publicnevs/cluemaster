import 'package:clue_master/data/models/clue.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:clue_master/data/models/item.dart';
import 'package:clue_master/features/shared/media_widgets.dart';
import 'package:clue_master/features/shared/widgets/flashlight_widget.dart';
import 'package:clue_master/features/shared/widgets/caesar_cipher_widget.dart';
import 'package:clue_master/features/shared/widgets/info_item_widgets.dart';

class AdminItemDetailView extends StatelessWidget {
  final Item item;

  const AdminItemDetailView({super.key, required this.item});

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
            if (item.examineText != null && item.examineText!.isNotEmpty) ...[
              _buildSectionHeader(context, 'Bei genauerer Betrachtung...'),
              const SizedBox(height: 8),
              Card(
                color: Colors.amber.withOpacity(0.15),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Colors.amber),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.examineText!,
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
      return Icon(iconData, size: 150, color: Colors.amber[200]);
    }

    switch (item.itemCategory) {
      case ItemCategory.INTERACTIVE:
        switch (item.content) {
          case 'flashlight':
            return const FlashlightWidget();
          case 'caesar_cipher':
            return const CaesarCipherWidget();
          default:
            return Text('Unbekanntes interaktives Widget: ${item.content}');
        }
      case ItemCategory.INFO:
        switch (item.id) {
          case 'info_morse_alphabet':
            return const MorseAlphabetWidget();
          default:
            return Text('Unbekanntes Info-Item: ${item.id}');
        }
      case ItemCategory.REGULAR:
      default:
        switch (item.contentType) {
          case ItemContentType.text:
            return Text(item.content, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center);
          
          case ItemContentType.image:
            return item.content.startsWith('file://')
                ? Image.file(File(item.content.replaceFirst('file://', '')))
                : Image.asset(item.content);
          
          case ItemContentType.audio:
            return AudioPlayerWidget(path: item.content, mediaOptions: const MediaOptions());
          case ItemContentType.video:
            return VideoPlayerWidget(path: item.content, mediaOptions: const MediaOptions());
          default:
            return Text('Unbekannter Item-Inhaltstyp: ${item.contentType}');
        }
    }
  }
}