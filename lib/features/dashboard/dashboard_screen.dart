
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/models/hunt_progress.dart';
import 'package:clue_master/data/repositories/hunt_repository.dart';
import 'package:clue_master/features/admin/admin_editor_screen.dart';
import 'package:clue_master/features/admin/admin_geofence_editor_screen.dart';
import 'package:clue_master/features/admin/state/clue_editor_model.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'package:clue_master/features/clue/clue_detail_screen.dart';
import 'package:clue_master/features/dashboard/geofence_detail_screen.dart';
import 'package:clue_master/features/dashboard/geofence_map_screen.dart';
import 'package:clue_master/features/inventory/item_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final HuntRepository _huntRepository = HuntRepository();
  Future<List<Hunt>>? _huntsFuture;
  List<Hunt> _allHunts = [];
  List<Hunt> _filteredHunts = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _huntsFuture = _loadHunts();
    _searchController.addListener(_filterHunts);
  }

  Future<List<Hunt>> _loadHunts() async {
    final hunts = await _huntRepository.loadHunts();
    _allHunts = hunts;
    _filteredHunts = hunts;
    return hunts;
  }

  void _refreshHunts() {
    setState(() {
      _huntsFuture = _loadHunts();
    });
  }

  void _filterHunts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredHunts = _allHunts.where((hunt) {
        final huntNameMatch = hunt.name.toLowerCase().contains(query);
        final stationMatch = hunt.clues.values.any((clue) =>
            (clue.description ?? '').toLowerCase().contains(query) ||
            clue.code.toLowerCase().contains(query));
        final geofenceMatch = hunt.geofenceTriggers
            .any((geofence) => geofence.id.toLowerCase().contains(query));
        return huntNameMatch || stationMatch || geofenceMatch;
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshHunts,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Hunt>>(
        future: _huntsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hunts found.'));
          } else {
            return ListView.builder(
              itemCount: _filteredHunts.length,
              itemBuilder: (context, index) {
                final hunt = _filteredHunts[index];
                return ChangeNotifierProvider(
                  create: (_) => HuntProvider()..loadHunt(hunt),
                  child: Consumer<HuntProvider>(
                    builder: (context, huntProvider, child) {
                      return ExpansionTile(
                        title: Text(hunt.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        children: [
                          _buildStations(context, huntProvider),
                          _buildGeofences(context, huntProvider),
                        ],
                      );
                    },
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  Widget _buildStations(BuildContext context, HuntProvider huntProvider) {
    final hunt = huntProvider.hunt;
    final clues = hunt.clues.values.toList();
    clues.sort((a, b) => (a.description ?? '').compareTo(b.description ?? ''));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text('Stations', style: Theme.of(context).textTheme.titleLarge),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: clues.length,
          itemBuilder: (context, index) {
            final clue = clues[index];

            // NEU: Logik zur Erstellung des Anzeigenamens
            final displayName = (clue.name != null && clue.name!.isNotEmpty)
                ? '${clue.name} (${clue.code})' // Zeigt "Name (CODE)" an
                : clue.code;                  // Fallback: Zeigt nur den Code an

            return ListTile(
              title: Text(displayName), // <-- KORREKTUR
              subtitle: Text(clue.description ?? 'Keine Beschreibung'), // <-- KORREKTUR
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MultiProvider(
                        providers: [
                          ChangeNotifierProvider(
                            create: (_) => ClueEditorModel()..initialize(clue),
                          ),
                          ChangeNotifierProvider.value(
                            value: huntProvider, // Use the existing huntProvider
                          ),
                        ],
                        child: AdminEditorScreen(
                          hunt: hunt,
                          codeToEdit: clue.code,
                          existingCodes: hunt.clues.keys.toList(),
                        ),
                      ),
                    ),
                  );
                  if (result != null) {
                    _refreshHunts();
                  }
                },
              ),
              onTap: () async {
                final progress = await _huntRepository.loadOngoingProgress();
                if (mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ClueDetailScreen(
                        clue: clue,
                        hunt: hunt,
                        huntProgress: progress[hunt.name] ?? HuntProgress(huntName: hunt.name),
                        isLocationTrackingActive: false,
                      ),
                    ),
                  );
                }
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildGeofences(BuildContext context, HuntProvider huntProvider) {
    final hunt = huntProvider.hunt;
    final geofences = hunt.geofenceTriggers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Geofences', style: Theme.of(context).textTheme.titleLarge),
              if (hunt.geofenceTriggers.isNotEmpty)
                ElevatedButton.icon(
                  icon: const Icon(Icons.map),
                  label: const Text('View on Map'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GeofenceMapScreen(geofences: hunt.geofenceTriggers),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: geofences.length,
          itemBuilder: (context, index) {
            final geofence = geofences[index];
            return ListTile(
              title: Text(geofence.id),
              subtitle: Text('Lat: ${geofence.latitude}, Lon: ${geofence.longitude}, Radius: ${geofence.radius}m'),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminGeofenceEditorScreen(
                        hunt: hunt,
                        existingTrigger: geofence,
                        onSave: (trigger) {
                          final index = hunt.geofenceTriggers.indexWhere((t) => t.id == trigger.id);
                          if (index != -1) {
                            hunt.geofenceTriggers[index] = trigger;
                          } else {
                            hunt.geofenceTriggers.add(trigger);
                          }
                          huntProvider.updateGeofences(hunt.geofenceTriggers);
                          Navigator.pop(context, true);
                        },
                        existingTriggerIds: hunt.geofenceTriggers.map((t) => t.id).toList(),
                      ),
                    ),
                  );
                  if (result == true) {
                    _refreshHunts();
                  }
                },
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GeofenceDetailScreen(geofence: geofence),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
