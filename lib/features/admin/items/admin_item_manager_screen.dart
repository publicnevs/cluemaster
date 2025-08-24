// lib/features/admin/items/admin_item_manager_screen.dart
import 'package:flutter/material.dart';
import '../../../data/models/hunt.dart';
import '../../../data/models/item.dart';
import '../../../data/repositories/hunt_repository.dart';
import '../../../data/repositories/item_repository.dart';

enum ItemManagerTab { mission, global }

class AdminItemManagerScreen extends StatefulWidget {
  final Hunt hunt;
  const AdminItemManagerScreen({super.key, required this.hunt});

  @override
  State<AdminItemManagerScreen> createState() => _AdminItemManagerScreenState();
}

class _AdminItemManagerScreenState extends State<AdminItemManagerScreen>
    with SingleTickerProviderStateMixin {
  final _huntRepo = HuntRepository();
  final _itemRepo = ItemRepository();

  late TabController _tab;
  late Hunt _hunt;
  List<Item> _allGlobal = [];
  Set<String> _selectedGlobalIds = {};

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _hunt = widget.hunt;
    _selectedGlobalIds = _hunt.globalItemIds.toSet();
    _load();
  }

  Future<void> _load() async {
    _allGlobal = await _itemRepo.loadGlobalItems();
    setState(() {});
  }

  Future<void> _addMissionItem() async {
    final ctrl = TextEditingController();
    final created = await showDialog<Item?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Neues Missions-Item'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Abbrechen')),
          ElevatedButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              final item = Item(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name,
                scope: ItemScope.mission,
                missionId: _hunt.name, // bei dir ist name die ID der Mission
              );
              Navigator.of(ctx).pop(item);
            },
            child: const Text('Erstellen'),
          ),
        ],
      ),
    );
    if (created != null) {
      final newMap = Map<String, Item>.from(_hunt.items);
      newMap[created.id] = created;
      _hunt = _hunt.copyWith(items: newMap);
      await _huntRepo.saveHunt(_hunt);
      setState(() {});
    }
  }//

  Future<void> _deleteMissionItem(Item item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text('Item "${item.name}" wirklich löschen?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Abbrechen')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Löschen')),
        ],
      ),
    );
    if (ok == true) {
      final newMap = Map<String, Item>.from(_hunt.items)..remove(item.id);
      _hunt = _hunt.copyWith(items: newMap);
      await _huntRepo.saveHunt(_hunt);
      setState(() {});
    }
  }

  Future<void> _toggleGlobal(String id) async {
    setState(() {
      if (_selectedGlobalIds.contains(id)) _selectedGlobalIds.remove(id);
      else _selectedGlobalIds.add(id);
    });
  }

  Future<void> _saveGlobalSelection() async {
    _hunt = _hunt.copyWith(globalItemIds: _selectedGlobalIds.toList());
    await _huntRepo.saveHunt(_hunt);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Globale Items gespeichert')));
    }
  }

  Future<void> _setStartItems() async {
    // einfacher Multi-Select auf Basis Missions+Global
    final allMission = _hunt.items.values.toList();
    final allGlobal = _allGlobal.where((g) => _selectedGlobalIds.contains(g.id)).toList();
    final options = [...allMission, ...allGlobal];
    final selected = _hunt.startingItemIds.toSet();
    final res = await showDialog<Set<String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setLocal) {
        return AlertDialog(
          title: const Text('Start-Items auswählen'),
          content: SizedBox(
            width: 400,
            height: 420,
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (ctx, i) {
                final it = options[i];
                final checked = selected.contains(it.id);
                return CheckboxListTile(
                  value: checked,
                  title: Text(it.name),
                  onChanged: (v) => setLocal(() {
                    if (v == true) { selected.add(it.id); } else { selected.remove(it.id); }
                  }),
                );
              },
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Abbrechen')),
            ElevatedButton(onPressed: () => Navigator.of(ctx).pop(selected), child: const Text('Speichern')),
          ],
        );
      }),
    );
    if (res != null) {
      _hunt = _hunt.copyWith(startingItemIds: res.toList());
      await _huntRepo.saveHunt(_hunt);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Start-Items gespeichert')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final missionItems = _hunt.items.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Items verwalten'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Mission'),
            Tab(text: 'Global'),
          ],
        ),
        actions: [
          TextButton(onPressed: _setStartItems, child: const Text('Start-Items', style: TextStyle(color: Colors.white))),
          if (_tab.index == 1)
            TextButton(onPressed: _saveGlobalSelection, child: const Text('Speichern', style: TextStyle(color: Colors.white))),
        ],
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          // Mission-Tab
          Column(
            children: [
              const SizedBox(height: 8),
              ElevatedButton.icon(onPressed: _addMissionItem, icon: const Icon(Icons.add), label: const Text('Neues Missions-Item')),
              Expanded(
                child: ListView.builder(
                  itemCount: missionItems.length,
                  itemBuilder: (ctx, i) {
                    final it = missionItems[i];
                    return ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: Text(it.name),
                      subtitle: const Text('scope: mission'),
                      trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _deleteMissionItem(it)),
                    );
                  },
                ),
              ),
            ],
          ),
          // Global-Tab
          ListView.builder(
            itemCount: _allGlobal.length,
            itemBuilder: (ctx, i) {
              final it = _allGlobal[i];
              final checked = _selectedGlobalIds.contains(it.id);
              return CheckboxListTile(
                value: checked,
                title: Text(it.name),
                onChanged: (_) => _toggleGlobal(it.id),
              );
            },
          ),
        ],
      ),
    );
  }
}
