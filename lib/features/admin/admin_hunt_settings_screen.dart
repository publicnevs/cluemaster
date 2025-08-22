// lib/features/admin/admin_hunt_settings_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import '../../data/models/item.dart';

class AdminHuntSettingsScreen extends StatefulWidget {
  final Hunt? hunt;
  final List<String> existingHuntNames;

  const AdminHuntSettingsScreen({
    super.key,
    this.hunt,
    this.existingHuntNames = const [],
  });

  @override
  State<AdminHuntSettingsScreen> createState() =>
      _AdminHuntSettingsScreenState();
}

class _AdminHuntSettingsScreenState extends State<AdminHuntSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clueService = ClueService();
  final _imagePicker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _briefingTextController;
  late TextEditingController _targetTimeController;
  late TextEditingController _primaryColorController;
  String? _briefingImagePath;
  String? _selectedFontFamily;
  
  // HINZUGEFÜGT: State für die neue Checkbox
  late bool _allowRiddleSkips;

  List<Item> _allAvailableItems = [];
  bool _isLoadingItems = true;

  late Set<String> _selectedStartItemIds;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.hunt?.name ?? '');
    _briefingTextController =
        TextEditingController(text: widget.hunt?.briefingText ?? '');
    _targetTimeController = TextEditingController(
      text: widget.hunt?.targetTimeInMinutes?.toString() ?? '',
    );
    _primaryColorController = TextEditingController(text: widget.hunt?.primaryColorHex ?? 'FFC107');
    _briefingImagePath = widget.hunt?.briefingImageUrl;
    _selectedStartItemIds = Set<String>.from(widget.hunt?.startingItemIds ?? []);
    _selectedFontFamily = widget.hunt?.fontFamily;
    
    // HINZUGEFÜGT: Initialisiert den Wert der Checkbox
    _allowRiddleSkips = widget.hunt?.allowRiddleSkips ?? false;

    _loadAllItems();
  }

  Future<void> _loadAllItems() async {
    setState(() => _isLoadingItems = true);
    
    final globalItems = await _clueService.loadGlobalItems();
    final huntItems = widget.hunt?.items.values.toList() ?? [];

    final allItemsMap = { for (var item in huntItems) item.id : item };
    for (var gItem in globalItems) {
      allItemsMap.putIfAbsent(gItem.id, () => gItem);
    }
    
    final combinedList = allItemsMap.values.toList();
    combinedList.sort((a, b) => a.name.compareTo(b.name));

    if (mounted) {
      setState(() {
        _allAvailableItems = combinedList;
        _isLoadingItems = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _briefingTextController.dispose();
    _targetTimeController.dispose();
    _primaryColorController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = pickedFile.path.split('/').last;
      final savedImage =
          await File(pickedFile.path).copy('${appDir.path}/$fileName');
      setState(() {
        _briefingImagePath = 'file://${savedImage.path}';
      });
    }
  }

  Future<void> _saveHunt() async {
    if (_formKey.currentState!.validate()) {
      final allHunts = await _clueService.loadHunts();

      final targetTimeText = _targetTimeController.text.trim();
      final int? targetTime =
          targetTimeText.isNotEmpty ? int.tryParse(targetTimeText) : null;

      final updatedHunt = Hunt(
        name: _nameController.text.trim(),
        briefingText: _briefingTextController.text.trim().isEmpty
            ? null
            : _briefingTextController.text.trim(),
        briefingImageUrl: _briefingImagePath,
        targetTimeInMinutes: targetTime,
        clues: widget.hunt?.clues ?? {},
        items: widget.hunt?.items ?? {},
        startingItemIds: _selectedStartItemIds.toList(),
        geofenceTriggers: widget.hunt?.geofenceTriggers ?? [],
        primaryColorHex: _primaryColorController.text.trim(),
        fontFamily: _selectedFontFamily,
        clueOrder: widget.hunt?.clueOrder ?? [],
        // HINZUGEFÜGT: Speichert den Wert der Checkbox
        allowRiddleSkips: _allowRiddleSkips,
      );

      if (widget.hunt == null) {
        allHunts.add(updatedHunt);
      } else {
        final index = allHunts.indexWhere((h) => h.name == widget.hunt!.name);
        if (index != -1) {
          allHunts[index] = updatedHunt;
        }
      }

      await _clueService.saveHunts(allHunts);
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.hunt == null ? 'Neue Mission' : 'Missions-Einstellungen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveHunt,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Basis-Einstellungen', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name der Mission',
                hintText: 'z.B. Schatzsuche im Park',
              ),
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) {
                  return 'Der Name darf nicht leer sein.';
                }
                if (widget.existingHuntNames.any((element) =>
                    element.toLowerCase() == name.toLowerCase() &&
                    name.toLowerCase() != widget.hunt?.name.toLowerCase())) {
                  return 'Eine Mission mit diesem Namen existiert bereits.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _targetTimeController,
              decoration: const InputDecoration(
                labelText: 'Optionale Zielzeit (in Minuten)',
                hintText: 'z.B. 60 für eine Stunde',
                prefixIcon: Icon(Icons.timer_outlined),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            
            // HINZUGEFÜGT: Die neue Checkbox für die Gameplay-Einstellung
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Spielern das Überspringen von Rätseln erlauben'),
              subtitle: const Text('Fügt eine Option im Spielermenü hinzu (gegen Punktabzug).'),
              value: _allowRiddleSkips,
              onChanged: (value) {
                setState(() {
                  _allowRiddleSkips = value ?? false;
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            
            const Divider(height: 40),
            Text('Optionales Missions-Briefing', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _briefingTextController,
              decoration: const InputDecoration(
                labelText: 'Story-Einleitung',
                hintText: 'Agent 00Sven, Ihre Mission...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade700),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _briefingImagePath != null
                  ? Image.file(File(_briefingImagePath!.replaceFirst('file://', '')), fit: BoxFit.cover)
                  : const Center(child: Text('Kein Briefing-Bild')),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text('Bild auswählen'),
                ),
                const SizedBox(width: 8),
                if (_briefingImagePath != null)
                  TextButton.icon(
                    onPressed: () => setState(() => _briefingImagePath = null),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Bild entfernen'),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  )
              ],
            ),

            const Divider(height: 40),
            Text('Start-Ausrüstung', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            _isLoadingItems
              ? const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator()))
              : _allAvailableItems.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Text('Du musst zuerst Items in der Item-Bibliothek oder der globalen Werkzeugkiste anlegen, um sie hier auswählen zu können.', textAlign: TextAlign.center),
                  )
                : Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: _allAvailableItems.map((item) {
                          final isGlobal = item.itemCategory == ItemCategory.INFO || item.itemCategory == ItemCategory.INTERACTIVE;
                          
                          return CheckboxListTile(
                            title: Row(
                              children: [
                                Text(item.name),
                                if (isGlobal) ...[
                                  const SizedBox(width: 8),
                                  const Icon(Icons.public, size: 16, color: Colors.cyan),
                                ]
                              ],
                            ),
                            subtitle: Text(
                              isGlobal ? 'ID: ${item.id} (Global)' : 'ID: ${item.id}', 
                              style: const TextStyle(color: Colors.grey)
                            ),
                            value: _selectedStartItemIds.contains(item.id),
                            onChanged: (bool? value) {
                              setState(() {
                                if (value == true) {
                                  _selectedStartItemIds.add(item.id);
                                } else {
                                  _selectedStartItemIds.remove(item.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ),
            
            const Divider(height: 40),
            Text('Design & Aussehen', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _primaryColorController,
              decoration: const InputDecoration(
                labelText: 'Primärfarbe (Hex-Code)',
                hintText: 'z.B. FF4081 für Pink',
                prefixIcon: Icon(Icons.color_lens_outlined),
              ),
              maxLength: 6,
              validator: (value) {
                if (value == null || !RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(value)) {
                  return 'Bitte gültigen 6-stelligen Hex-Code eingeben.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              value: _selectedFontFamily,
              items: const [
                DropdownMenuItem(value: null, child: Text('Standard-Schriftart')),
                DropdownMenuItem(value: 'SpecialElite', child: Text('SpecialElite (Schreibmaschine)')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedFontFamily = value;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Schriftart für Überschriften',
                prefixIcon: Icon(Icons.font_download_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
