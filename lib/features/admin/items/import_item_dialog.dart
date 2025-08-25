import 'package:flutter/material.dart';
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/models/item.dart';
import 'package:clue_master/data/repositories/hunt_repository.dart';

class ImportItemDialog extends StatefulWidget {
  final Function(List<Item>) onItemsImported;
  final String currentHuntId;

  const ImportItemDialog({super.key, required this.onItemsImported, required this.currentHuntId});

  @override
  State<ImportItemDialog> createState() => _ImportItemDialogState();
}

class _ImportItemDialogState extends State<ImportItemDialog> {
  final HuntRepository _huntRepository = HuntRepository();
  List<Hunt> _availableHunts = [];
  Hunt? _selectedMission;
  Map<String, Item> _selectedItems = {}; // Map to store selected items by ID

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHunts();
  }

  Future<void> _loadHunts() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final allHunts = await _huntRepository.loadHunts();
      _availableHunts = allHunts.where((hunt) => hunt.name != widget.currentHuntId).toList();
    } catch (e) {
      debugPrint('Error loading hunts: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AlertDialog(
        content: Center(child: CircularProgressIndicator()),
      );
    }

    return AlertDialog(
      title: Text(_selectedMission == null ? 'Mission auswählen' : 'Items auswählen'),
      content: SizedBox(
        width: double.maxFinite,
        child: _selectedMission == null
            ? _buildMissionSelectionList()
            : _buildItemSelectionList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        if (_selectedMission != null)
          ElevatedButton(
            onPressed: _selectedItems.isEmpty
                ? null
                : () {
                    Navigator.of(context).pop();
                    widget.onItemsImported(_selectedItems.values.toList());
                  },
            child: const Text('Importieren'),
          ),
      ],
    );
  }

  Widget _buildMissionSelectionList() {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: _availableHunts.length,
      itemBuilder: (context, index) {
        final hunt = _availableHunts[index];
        return ListTile(
          title: Text(hunt.name),
          onTap: () {
            setState(() {
              _selectedMission = hunt;
              _selectedItems.clear(); // Clear previously selected items
            });
          },
        );
      },
    );
  }

  Widget _buildItemSelectionList() {
    final items = _selectedMission!.items.values.toList();
    if (items.isEmpty) {
      return const Center(child: Text('Keine Items in dieser Mission.'));
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return CheckboxListTile(
          title: Text(item.name),
          value: _selectedItems.containsKey(item.id),
          onChanged: (bool? selected) {
            setState(() {
              if (selected == true) {
                _selectedItems[item.id] = item;
              } else {
                _selectedItems.remove(item.id);
              }
            });
          },
        );
      },
    );
  }
}
