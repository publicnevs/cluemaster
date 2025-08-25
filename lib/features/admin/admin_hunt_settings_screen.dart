
import 'dart:io';
import 'package:clue_master/features/admin/admin_item_editor_screen.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../data/models/item.dart';
import '../../core/services/ai_service.dart';
import 'state/hunt_provider.dart';
import 'services/editor_media_service.dart';
import 'widgets/ai_image_generator_dialog.dart';

class AdminHuntSettingsScreen extends StatefulWidget {
  const AdminHuntSettingsScreen({super.key});

  @override
  State<AdminHuntSettingsScreen> createState() => _AdminHuntSettingsScreenState();
}

class _AdminHuntSettingsScreenState extends State<AdminHuntSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final HuntProvider _huntProvider;
  late final TextEditingController _nameController;
  late final TextEditingController _briefingTextController;
  late final ValueNotifier<String?> _briefingImagePathNotifier;
  
  bool _isStartItemsExpanded = true;
  bool _isLibraryExpanded = false;

  @override
  void initState() {
    super.initState();
    _huntProvider = Provider.of<HuntProvider>(context, listen: false);
    final hunt = _huntProvider.hunt;
    _nameController = TextEditingController(text: hunt.name);
    _briefingTextController = TextEditingController(text: hunt.briefingText ?? '');
    _briefingImagePathNotifier = ValueNotifier<String?>(hunt.briefingImageUrl);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _briefingTextController.dispose();
    _briefingImagePathNotifier.dispose();
    super.dispose();
  }

  Future<void> _saveHunt() async {
    if (_formKey.currentState!.validate()) {
      await _huntProvider.updateHuntSettings(
        _nameController.text,
        _briefingTextController.text,
        _briefingImagePathNotifier.value,
        _huntProvider.hunt.targetTimeInMinutes,
        _huntProvider.hunt.allowRiddleSkips,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mission "${_nameController.text}" gespeichert.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _editItem(Item item) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => AdminItemEditorScreen(
        existingItem: item,
        existingItemIds: _huntProvider.hunt.items.keys.toList(),
        onSave: (updatedItem) {
          setState(() {
            _huntProvider.hunt.items[updatedItem.id] = updatedItem;
          });
           Navigator.of(context).pop();
        },
      ),
    ));
  }

  void _removeItemFromStart(Item item) {
    setState(() {
      _huntProvider.hunt.startingItemIds.remove(item.id);
    });
  }

  void _addItemToStart(Item item) {
    if (!_huntProvider.hunt.startingItemIds.contains(item.id)) {
      setState(() {
        _huntProvider.hunt.startingItemIds.add(item.id);
      });
    }
  }

  void _deleteItemFromLibrary(Item item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Item endgültig löschen?'),
        content: Text('Möchtest du "${item.name}" wirklich endgültig aus der Item-Bibliothek dieser Mission löschen?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Abbrechen')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Löschen', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _huntProvider.hunt.items.remove(item.id);
        _huntProvider.hunt.startingItemIds.remove(item.id);
      });
    }
  }
  
  void _createNewItem() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => AdminItemEditorScreen(
        existingItemIds: _huntProvider.hunt.items.keys.toList(),
        onSave: (savedItem) {
          setState(() {
            _huntProvider.hunt.items[savedItem.id] = savedItem;
          });
           Navigator.of(context).pop();
        },
      ),
    ));
  }


  @override
  Widget build(BuildContext context) {
    final mediaService = EditorMediaService();
    final aiService = AiService();
    
    final startItems = _huntProvider.hunt.startingItemIds
        .map((id) => _huntProvider.hunt.items[id])
        .where((item) => item != null)
        .cast<Item>()
        .toList();
    final libraryItems = _huntProvider.hunt.items.values.toList();

    Future<void> handleImageSelection(Future<String?> Function() getImage) async {
      final newPath = await getImage();
      if (newPath != null) {
        _briefingImagePathNotifier.value = newPath;
      }
    }

    Future<String?> pickImageFromCamera() async {
      return await mediaService.pickMedia(ImageSource.camera, 'image');
    }

    Future<String?> pickImageFromGallery() async {
      return await mediaService.pickMedia(ImageSource.gallery, 'image');
    }

    Future<String?> generateAiImage() async {
      final imagePath = await showDialog<String>(
        context: context,
        builder: (_) => AiImageGeneratorDialog(aiService: aiService),
      );
      if (imagePath != null) {
        return 'file://$imagePath';
      }
      return null;
    }

    return Scaffold(
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Basis-Einstellungen', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name der Mission'),
              validator: (value) => (value?.trim().isEmpty ?? true) ? 'Der Name darf nicht leer sein.' : null,
            ),
            const Divider(height: 40),
            Text('Optionales Missions-Briefing', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _briefingTextController,
              decoration: const InputDecoration(labelText: 'Story-Einleitung', border: OutlineInputBorder()),
              maxLines: 6,
            ),
            const SizedBox(height: 16),
            
            ValueListenableBuilder<String?>(
              valueListenable: _briefingImagePathNotifier,
              builder: (context, briefingImagePath, child) {
                return Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade700),
                    borderRadius: BorderRadius.circular(8),
                    image: briefingImagePath != null
                        ? DecorationImage(
                            image: FileImage(File(
                                briefingImagePath.replaceFirst('file://', ''))),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: briefingImagePath == null
                      ? const Center(child: Text('Kein Briefing-Bild'))
                      : null,
                );
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => handleImageSelection(pickImageFromCamera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamera'),
                ),
                ElevatedButton.icon(
                  onPressed: () => handleImageSelection(pickImageFromGallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galerie'),
                ),
                ElevatedButton.icon(
                  onPressed: () => handleImageSelection(generateAiImage),
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: const Text('KI-Bild'),
                ),
                ValueListenableBuilder<String?>(
                  valueListenable: _briefingImagePathNotifier,
                  builder: (context, briefingImagePath, child) {
                    if (briefingImagePath == null) {
                      return const SizedBox.shrink();
                    }
                    return TextButton.icon(
                      onPressed: () {
                        _briefingImagePathNotifier.value = null;
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Entfernen'),
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.redAccent),
                    );
                  },
                )
              ],
            ),
            
            const Divider(height: 40),
            Text('Start-Items verwalten', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),

            ExpansionPanelList(
              expansionCallback: (int index, bool isExpanded) {
                setState(() {
                  if (index == 0) _isStartItemsExpanded = !isExpanded;
                  if (index == 1) _isLibraryExpanded = !isExpanded;
                });
              },
              children: [
                ExpansionPanel(
                  headerBuilder: (context, isExpanded) => ListTile(title: Text('Start-Items dieser Mission (${startItems.length})')),
                  body: Column(
                    children: [
                      if (startItems.isEmpty) const ListTile(title: Text('Keine Start-Items ausgewählt.')),
                      ...startItems.map((item) => ListTile(
                        leading: const Icon(Icons.vpn_key_outlined),
                        title: Text(item.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editItem(item)),
                            IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent), onPressed: () => _removeItemFromStart(item)),
                          ],
                        ),
                      )),
                    ],
                  ),
                  isExpanded: _isStartItemsExpanded,
                ),
                ExpansionPanel(
                  headerBuilder: (context, isExpanded) => ListTile(title: Text('Verfügbare Items dieser Mission (${libraryItems.length})')),
                  body: Column(
                    children: [
                      ...libraryItems.map((item) {
                        final isAdded = _huntProvider.hunt.startingItemIds.contains(item.id);
                        return ListTile(
                          leading: const Icon(Icons.inventory_2_outlined),
                          title: Text(item.name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(isAdded ? Icons.check_circle : Icons.add_circle_outline, color: isAdded ? Colors.green : null),
                                onPressed: isAdded ? null : () => _addItemToStart(item),
                              ),
                              IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editItem(item)),
                              IconButton(icon: const Icon(Icons.delete_forever_outlined, color: Colors.red), onPressed: () => _deleteItemFromLibrary(item)),
                            ],
                          ),
                        );
                      }).toList(),
                      ListTile(
                        leading: const Icon(Icons.add_box_outlined),
                        title: const Text('Neues Item erstellen...'),
                        onTap: _createNewItem,
                      )
                    ],
                  ),
                  isExpanded: _isLibraryExpanded,
                ),
              ],
            ),

            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _saveHunt,
              icon: const Icon(Icons.save),
              label: const Text('Mission speichern'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
            ),
          ],
        ),
      ),
    );
  }
}
