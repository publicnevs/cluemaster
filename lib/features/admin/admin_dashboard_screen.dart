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
import 'package:clue_master/features/home/hunt_selection_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final Hunt hunt;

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
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HuntProvider()..loadHunt(widget.hunt),
      child: Builder(builder: (context) {
        final huntProvider = Provider.of<HuntProvider>(context);
        
        // NEU: Diese Funktion kapselt die Navigationslogik.
        void exitAdminMode() {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }

        return WillPopScope(
          // Fängt den "Zurück"-Button des Systems ab
          onWillPop: () async {
            exitAdminMode();
            // `false` zurückgeben, da wir die Navigation selbst übernehmen
            return false;
          },
          child: Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mission Editor',
                    style: TextStyle(fontSize: 20),
                  ),
                  Text(
                    huntProvider.hunt.name,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.checklist),
                  tooltip: 'Entwickler-Checkliste',
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DevChecklistScreen())),
                ),
                IconButton(
                  icon: const Icon(Icons.exit_to_app),
                  tooltip: 'Zurück zur User-Ansicht',
                  onPressed: exitAdminMode, // Verwendet die neue gekapselte Funktion
                ),
                // Light/Dark Mode Button
                IconButton(
                  icon: Icon(
                    Provider.of<ThemeProvider>(context).currentGlobalThemeMode == GlobalThemeMode.light
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                  ),
                  tooltip: 'Helles/Dunkles Design wechseln',
                  onPressed: () {
                    Provider.of<ThemeProvider>(context, listen: false).toggleGlobalTheme();
                  },
                ),
              ],
              bottom: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(icon: Icon(Icons.settings_outlined), child: Text('Mis.', style: TextStyle(fontSize: 10))),
                  Tab(icon: Icon(Icons.list_alt_outlined), child: Text('Station', style: TextStyle(fontSize: 10))),
                  Tab(icon: Icon(Icons.location_on), child: Text('Geo', style: TextStyle(fontSize: 10))),
                  Tab(icon: Icon(Icons.inventory_2_outlined), child: Text('Items', style: TextStyle(fontSize: 10))),
                  Tab(icon: Icon(Icons.hub_outlined), child: Text('Flow', style: TextStyle(fontSize: 10))),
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
              ],
            ),
          ),
        );
      }),
    );
  }
}