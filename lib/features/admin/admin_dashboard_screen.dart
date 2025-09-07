// lib/features/admin/admin_dashboard_screen.dart

import 'package:clue_master/core/services/api_service.dart';
import 'package:clue_master/core/services/import_export_service.dart';
import 'package:clue_master/data/repositories/hunt_repository.dart';
import 'package:clue_master/features/admin/dev_checklist_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/hunt.dart';
import 'admin_hunt_settings_screen.dart';
import 'admin_mission_control_screen.dart';
import 'state/hunt_provider.dart';
import 'package:clue_master/features/admin/items/admin_item_manager_screen.dart';
import 'stations_tab_view.dart';
import 'admin_geofence_list_screen.dart';
import 'admin_map_view.dart';

class AdminDashboardScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminDashboardScreen({super.key, required this.hunt});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final HuntRepository _huntRepository = HuntRepository();
  final ApiService _apiService = ApiService();
  final ImportExportService _importExportService = ImportExportService();

  bool _isWorkingCopy = false;
  bool _isCheckingIn = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _checkIfWorkingCopy();
  }
  
  Future<void> _checkIfWorkingCopy() async {
    final workingCopies = await _huntRepository.loadWorkingCopies();
    if (mounted) {
      setState(() {
        _isWorkingCopy = workingCopies.any((h) => h.name == widget.hunt.name);
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  
  Future<void> _checkinAndClose() async {
    if (_isCheckingIn) return;
    setState(() { _isCheckingIn = true; });

    final huntProvider = Provider.of<HuntProvider>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);

    try {
      messenger.showSnackBar(
        const SnackBar(content: Text('Speichere und packe Mission...')),
      );
      
      // Save any pending changes first
      await huntProvider.saveChanges();
      
      final huntPackage = await _importExportService.createHuntPackage(huntProvider.hunt);
      if (huntPackage == null) {
        throw Exception('Konnte Missions-Paket nicht erstellen.');
      }
      
      messenger.showSnackBar(
        const SnackBar(content: Text('Lade Mission auf Server hoch...')),
      );

      final success = await _apiService.checkinMission(
        '${huntProvider.hunt.name}.cluemaster', 
        huntPackage
      );

      if (success) {
        // On success, delete the local working copy
        await _huntRepository.deleteWorkingCopy(huntProvider.hunt.name);
        
        if (mounted) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Erfolgreich eingecheckt!'), backgroundColor: Colors.green),
          );
          Navigator.of(context).pop();
        }
      } else {
        throw Exception('Der Server hat den Check-in abgelehnt.');
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Fehler beim Check-in: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _isCheckingIn = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HuntProvider()..loadHunt(widget.hunt),
      child: Builder(builder: (context) {
        final huntProvider = Provider.of<HuntProvider>(context);

        void exitAdminMode() {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Admin Dashboard", style: TextStyle(fontSize: 18)),
                Text(
                  huntProvider.hunt.name,
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withAlpha((255 * 0.7).round())),
                ),
              ],
            ),
            actions: [
              if (_isWorkingCopy)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ElevatedButton.icon(
                    onPressed: _isCheckingIn ? null : _checkinAndClose,
                    icon: _isCheckingIn 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white,)) 
                        : const Icon(Icons.cloud_upload_outlined),
                    label: const Text('Check-in & Schließen'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.checklist_rtl),
                tooltip: 'Entwickler-Checkliste',
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DevChecklistScreen()));
                },
              ),
              IconButton(
                icon: const Icon(Icons.exit_to_app),
                tooltip: 'Admin-Bereich verlassen',
                onPressed: exitAdminMode,
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabs: const [
                Tab(icon: Icon(Icons.settings_outlined), child: Text('Mis.', style: TextStyle(fontSize: 10))),
                Tab(icon: Icon(Icons.list_alt_outlined), child: Text('Station', style: TextStyle(fontSize: 10))),
                Tab(icon: Icon(Icons.location_on), child: Text('Geo', style: TextStyle(fontSize: 10))),
                Tab(icon: Icon(Icons.inventory_2_outlined), child: Text('Items', style: TextStyle(fontSize: 10))),
                Tab(icon: Icon(Icons.hub_outlined), child: Text('Flow', style: TextStyle(fontSize: 10))),
                Tab(icon: Icon(Icons.map_outlined), child: Text('Karte', style: TextStyle(fontSize: 10))),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              const AdminHuntSettingsScreen(),
              const StationsTabView(),
              const AdminGeofenceListScreen(),
              AdminItemManagerScreen(hunt: huntProvider.hunt),
              const AdminMissionControlScreen(),
              const AdminMapView(),
            ],
          ),
        );
      }),
    );
  }
}

