// lib/features/admin/items/admin_item_manager_screen.dart

import 'package:clue_master/data/models/library_component.dart';
import 'package:clue_master/features/admin/library/library_browser_screen.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import '../../../data/models/hunt.dart';
import '../../../data/models/item.dart';
import '../../../data/repositories/hunt_repository.dart';
import '../admin_item_editor_screen.dart';
import 'package:clue_master/features/admin/items/import_item_dialog.dart';
import 'package:clue_master/features/shared/widgets/flashlight_widget.dart';
import 'package:clue_master/features/shared/widgets/caesar_cipher_widget.dart';
import 'package:provider/provider.dart';
import '../state/hunt_provider.dart';

class AdminItemManagerScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminItemManagerScreen({super.key, required this.hunt});

  @override
  State<AdminItemManagerScreen> createState() => _AdminItemManagerScreenState();
}

class _AdminItemManagerScreenState extends State<AdminItemManagerScreen> {
  // *** KORREKTUR ***
  // Lokale Kopien der Item-Listen (`_huntItems`, `_selectedStartingItemIds`) wurden entfernt.
  // Das verhindert veraltete Daten. Die UI holt sich die Daten jetzt immer
  // frisch vom HuntProvider über den Consumer.

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Stellt sicher, dass der Provider beim ersten Aufbau des Widgets
    // die korrekte Hunt-Instanz lädt. `listen: false` ist hier wichtig,
    // da wir nur eine Aktion auslösen und keine UI-Updates abonnieren.
    Provider.of<HuntProvider>(context, listen: false).loadHunt(widget.hunt);
  }

  Future<void> _openItemEditor({Item? existingItem}) async {
    final huntProvider = Provider.of<HuntProvider>(context, listen: false);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminItemEditorScreen(
          existingItem: existingItem,
          // Wir übergeben eine Kopie der IDs, um Race Conditions zu vermeiden.
          existingItemIds: huntProvider.hunt.items.keys.toList(),
          onSave: (newItem) {
            // Die Logik zum Hinzufügen/Aktualisieren wird jetzt zentral im Provider gehandhabt.
            huntProvider.updateOrAddItem(existingItem, newItem);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // *** KORREKTUR: Der gesamte Body ist jetzt in einen Consumer gehüllt. ***
    // Das ist die wichtigste Änderung. Der Consumer "lauscht" auf den HuntProvider.
    // Immer wenn der Provider eine Änderung meldet (z.B. nach einem Import),
    // wird dieser Teil der UI automatisch neu gebaut und zeigt die neuen Daten an.
    // Das löst das Problem, dass importierte Items nicht erscheinen.
    return Consumer<HuntProvider>(
      builder: (context, huntProvider, child) {
        // Die Daten werden bei jedem Neuzeichnen frisch vom Provider geholt.
        final huntItems = huntProvider.hunt.items;
        final selectedStartingItemIds = Set<String>.from(huntProvider.hunt.startingItemIds);
        final sortedHuntItems = huntItems.values.toList()
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 80.0),
            children: [
              _buildSectionHeader(context, 'Standard-Ausrüstung'),
              ...HuntRepository.defaultGlobalItems.map((item) {
                return ListTile(
                  leading: _buildItemThumbnailWidget(item, size: 40),
                  title: Text(item.name),
                  subtitle: Text(item.description ?? ''),
                  onTap: () {
                    if (item.id == 'tool_flashlight') {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => Scaffold(
                                  appBar: AppBar(title: Text(item.name)),
                                  body: const FlashlightWidget())));
                    } else if (item.id == 'tool_caesar_cipher') {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => Scaffold(
                                  appBar: AppBar(title: Text(item.name)),
                                  body: const CaesarCipherWidget())));
                    }
                  },
                  trailing: Switch(
                    value: selectedStartingItemIds.contains(item.id),
                    onChanged: (bool selected) {
                      if (selected) {
                        selectedStartingItemIds.add(item.id);
                      } else {
                        selectedStartingItemIds.remove(item.id);
                      }
                      huntProvider.updateHuntItems(
                          huntItems, selectedStartingItemIds.toList());
                    },
                  ),
                );
              }),
              const Divider(height: 40, thickness: 1),
              _buildSectionHeader(context, 'Missions-Inventar'),
              if (sortedHuntItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: Text('Noch keine Items in dieser Mission.')),
                ),
              ...sortedHuntItems.map((item) {
                final bool isUsedAsReward = huntProvider.hunt.clues.values.any(
                    (clue) => clue.rewards.any((reward) => reward.itemId == item.id));

                final List<String> statusTags = [];
                if (isUsedAsReward) {
                  statusTags.add('BELOHNUNG');
                }

                return ListTile(
                  leading: _buildItemThumbnailWidget(item, size: 40),
                  title: Text(item.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.description ?? ''),
                      if (statusTags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            statusTags.join(', '),
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                    ],
                  ),
                  onTap: () => _openItemEditor(existingItem: item),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: selectedStartingItemIds.contains(item.id),
                        onChanged: (bool selected) {
                           if (selected) {
                            selectedStartingItemIds.add(item.id);
                          } else {
                            selectedStartingItemIds.remove(item.id);
                          }
                          huntProvider.updateHuntItems(
                              huntItems, selectedStartingItemIds.toList());
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Bearbeiten',
                        onPressed: () => _openItemEditor(existingItem: item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        tooltip: 'Löschen',
                        onPressed: () async {
                           final bool? confirm = await showDialog<bool>(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Item löschen?'),
                                content: Text('Möchtest du das Item "${item.name}" wirklich löschen?'),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: const Text('Abbrechen'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: const Text('Löschen', style: TextStyle(color: Colors.redAccent)),
                                  ),
                                ],
                              );
                            },
                          );
                          if (confirm == true) {
                            huntProvider.deleteItem(item.id);
                          }
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),
              const Divider(height: 40, thickness: 1),
              _buildSectionHeader(context, 'Aktionen'),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Neues Item erstellen'),
                      onPressed: () => _openItemEditor(),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.download_for_offline_outlined),
                      label: const Text('Item aus Bibliothek importieren'),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LibraryBrowserScreen(
                              requiredComponentType: LibraryComponentType.item,
                              onImportSelected: (component) {
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  if (component.type == LibraryComponentType.item) {
                                    huntProvider.importComponent(component);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('${component.displayName} importiert!'), backgroundColor: Colors.green),
                                    );
                                  }
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.download),
                      label: const Text('Item aus anderer Mission importieren'),
                      onPressed: () async {
                        final importedItems = await showDialog<List<Item>>(
                          context: context,
                          builder: (BuildContext context) {
                            return ImportItemDialog(
                              currentHuntId: widget.hunt.name,
                              onItemsImported: (items) {
                                Navigator.of(context).pop(items);
                              },
                            );
                          },
                        );
                        if (importedItems != null && importedItems.isNotEmpty) {
                          huntProvider.importItemsToHunt(importedItems);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.bold),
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
        return Image.file(File(item.thumbnailPath.replaceFirst('file://', '')), width: size, height: size, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Icon(Icons.image_not_supported, size: size, color: Colors.white38));
      } else {
        return Image.asset(item.thumbnailPath, width: size, height: size, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Icon(Icons.image_not_supported, size: size, color: Colors.white38));
      }
    } else {
      return Icon(Icons.category_outlined, size: size, color: Colors.white38);
    }
  }
}

