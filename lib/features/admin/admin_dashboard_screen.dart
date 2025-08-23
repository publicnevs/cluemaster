// lib/features/admin/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../clue/clue_detail_screen.dart';
import 'admin_editor_screen.dart';
import 'admin_item_list_screen.dart';
import 'admin_geofence_list_screen.dart';
import 'admin_mission_control_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminDashboardScreen({super.key, required this.hunt});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ClueService _clueService = ClueService();
  late Hunt _currentHunt;

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
  }

  Future<void> _refreshHunt() async {
    final allHunts = await _clueService.loadHunts();
    if (mounted) {
      setState(() {
        _currentHunt = allHunts.firstWhere((h) => h.name == widget.hunt.name, orElse: () => _currentHunt);
      });
    }
  }

  Future<void> _saveClueChanges(Map<String, Clue> updatedClues) async {
    final allHunts = await _clueService.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == _currentHunt.name);
    if (index != -1) {
      allHunts[index].clues = updatedClues;
      await _clueService.saveHunts(allHunts);
      await _refreshHunt();
    }
  }

  Future<void> _deleteClue(String code) async {
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text('Station "$code" wirklich löschen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Löschen')),
        ],
      ),
    );
    if (confirm == true) {
      final updatedClues = Map<String, Clue>.from(_currentHunt.clues)..remove(code);
      await _saveClueChanges(updatedClues);
    }
  }
  
  Future<void> _duplicateClue(String codeToDuplicate) async {
    final originalClue = _currentHunt.clues[codeToDuplicate];
    if (originalClue == null) return;

    String newCodeBase = '${codeToDuplicate}_COPY';
    String newCode = newCodeBase;
    int counter = 1;
    while (_currentHunt.clues.containsKey(newCode)) {
      newCode = '${newCodeBase}_$counter';
      counter++;
    }

    final clueJson = originalClue.toJson();
    final newClue = Clue.fromJson(newCode, clueJson);
    
    newClue.solved = false;
    newClue.hasBeenViewed = false;
    newClue.viewedTimestamp = null;

    final updatedClues = Map<String, Clue>.from(_currentHunt.clues);
    updatedClues[newCode] = newClue;
    await _saveClueChanges(updatedClues);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Station als "$newCode" kopiert.')),
      );
    }
  }

  Future<void> _openEditor({String? codeToEdit}) async {
    if (!mounted) return;

    final result = await Navigator.push<Map<String, Clue>>(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) {
          return AdminEditorScreen(
            hunt: _currentHunt,
            codeToEdit: codeToEdit,
            existingClue: codeToEdit != null ? _currentHunt.clues[codeToEdit] : null,
            existingCodes: _currentHunt.clues.keys.toList(),
          );
        },
      ),
    );

    if (result != null) {
      final updatedMap = result;
      final updatedClues = Map<String, Clue>.from(_currentHunt.clues);
      
      if (codeToEdit != null && updatedMap.keys.first != codeToEdit) {
        updatedClues.remove(codeToEdit);
      }
      
      updatedClues.addAll(updatedMap);
      await _saveClueChanges(updatedClues);
    }
  }

  Future<void> _testClue(String code) async {
    final clueToTest = _currentHunt.clues[code];
    if (clueToTest == null || !mounted) return;

    final globalItems = await _clueService.loadGlobalItems();
    final allItemIds = {
      ..._currentHunt.items.keys,
      ...globalItems.map((item) => item.id),
    };

    final testProgress = HuntProgress(
      huntName: _currentHunt.name,
      startTime: DateTime.now(),
      collectedItemIds: allItemIds,
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClueDetailScreen(
          hunt: _currentHunt,
          clue: clueToTest,
          huntProgress: testProgress,
        ),
      ),
    );
    
    await _refreshHunt();
  }

  Future<void> _resetProgress() async {
    final updatedClues = Map<String, Clue>.from(_currentHunt.clues);
    for (var clue in updatedClues.values) {
      clue.solved = false;
      clue.hasBeenViewed = false;
      clue.viewedTimestamp = null;
    }
    
    for (var trigger in _currentHunt.geofenceTriggers) {
      trigger.hasBeenTriggered = false;
    }

    await _saveClueChanges(updatedClues);
     if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Spielfortschritt wurde zurückgesetzt.'), backgroundColor: Colors.green),
      );
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen))
      .then((_) => _refreshHunt());
  }

  @override
  Widget build(BuildContext context) {
    final clues = _currentHunt.clues;
    final codes = clues.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mission Planner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Fortschritt zurücksetzen',
            onPressed: _resetProgress,
          ),
        ],
      ),
      // GEÄNDERT: Der FloatingActionButton wird entfernt (CR16)
      // floatingActionButton: FloatingActionButton.extended(
      //   icon: const Icon(Icons.add),
      //   label: const Text('Neue Station'),
      //   onPressed: () => _openEditor(),
      // ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavIcon(
                      icon: Icons.hub_outlined,
                      label: 'Flow',
                      count: null,
                      onTap: () => _navigateTo(AdminMissionControlScreen(hunt: _currentHunt)),
                    ),
                    _buildNavIcon(
                      icon: Icons.inventory_2_outlined,
                      label: 'Items',
                      count: _currentHunt.items.length,
                      onTap: () => _navigateTo(AdminItemListScreen(hunt: _currentHunt)),
                    ),
                    _buildNavIcon(
                      icon: Icons.location_searching_rounded,
                      label: 'Geofence',
                      count: _currentHunt.geofenceTriggers.length,
                      onTap: () => _navigateTo(AdminGeofenceListScreen(hunt: _currentHunt)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            // GEÄNDERT: Die Row enthält jetzt den "Hinzufügen"-Button (CR16)
            child: Row(
              children: [
                const Icon(Icons.flag_outlined),
                const SizedBox(width: 8),
                Text(
                  'Stationen',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Neue Station erstellen',
                  onPressed: () => _openEditor(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: codes.length,
              itemBuilder: (_, i) {
                final code = codes[i];
                final clue = clues[code]!;
                String subtitleText = 'Typ: ${clue.type}';
                if (clue.isRiddle) {
                  subtitleText += ' (Rätsel)';
                }
                return ListTile(
                  title: Text(clue.name != null && clue.name!.isNotEmpty ? '${clue.name} ($code)' : code),
                  subtitle: Text(subtitleText),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.science_outlined, color: Colors.cyan),
                        tooltip: 'Station testen',
                        onPressed: () => _testClue(code),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_outlined, color: Colors.blueGrey),
                        tooltip: 'Station kopieren',
                        onPressed: () => _duplicateClue(code),
                      ),
                      IconButton(icon: const Icon(Icons.edit_note), onPressed: () => _openEditor(codeToEdit: code)),
                      IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => _deleteClue(code)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavIcon({required IconData icon, required String label, required int? count, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            const SizedBox(height: 4),
            Text(
              count != null ? '$label ($count)' : label,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}