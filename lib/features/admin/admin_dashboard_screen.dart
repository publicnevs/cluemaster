// lib/features/admin/admin_dashboard_screen.dart

import 'package:clue_master/features/admin/dev_checklist_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clue_master/core/theme/theme_provider.dart';

import '../../data/models/hunt.dart';
import 'admin_hunt_settings_screen.dart';
import 'admin_mission_control_screen.dart';
import 'state/hunt_provider.dart';
import 'package:clue_master/features/admin/items/admin_item_manager_screen.dart';
import 'stations_tab_view.dart';
import 'admin_geofence_list_screen.dart';
import 'package.clue_master/features/home/hunt_selection_screen.dart';
import 'admin_map_view.dart';

/// Der Haupt-Dashboard-Bildschirm für den Admin-Bereich.
///
/// Dieser Bildschirm bietet eine Tab-Navigation, um verschiedene Aspekte
/// einer ausgewählten [Hunt] zu verwalten, wie z.B. Einstellungen, Stationen,
/// Geofences und Items.
class AdminDashboardScreen extends StatefulWidget {
  /// Die [Hunt], die in diesem Dashboard verwaltet wird.
  final Hunt hunt;

  /// Erstellt eine Instanz von [AdminDashboardScreen].
  const AdminDashboardScreen({super.key, required this.hunt});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Stellt einen HuntProvider bereit, der mit der ausgewählten Jagd initialisiert wird.
    // Dies macht den Zustand der Jagd für alle untergeordneten Widgets verfügbar.
    return ChangeNotifierProvider(
      create: (_) => HuntProvider()..loadHunt(widget.hunt),
      child: Builder(builder: (context) {
        final huntProvider = Provider.of<HuntProvider>(context);

        /// Navigiert aus dem Admin-Bereich zurück zum Hauptbildschirm.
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
                          .withOpacity(0.7)),
                ),
              ],
            ),
            actions: [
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
