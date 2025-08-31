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
import 'admin_map_view.dart'; // <-- NEUER IMPORT HINZUFÜGEN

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
    // 1. ANZAHL DER TABS ERHÖHEN
    _tabController = TabController(length: 6, vsync: this);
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

        void exitAdminMode() {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }

        return WillPopScope(
          onWillPop: () async {
            exitAdminMode();
            return false;
          },
          child: Scaffold(
            appBar: AppBar(
              title: Column(
                // ... (unverändert)
              ),
              actions: [
                // ... (unverändert)
              ],
              bottom: TabBar(
                controller: _tabController,
                isScrollable: true, // Damit alle Tabs sicher Platz haben
                tabs: const [
                  Tab(icon: Icon(Icons.settings_outlined), child: Text('Mis.', style: TextStyle(fontSize: 10))),
                  Tab(icon: Icon(Icons.list_alt_outlined), child: Text('Station', style: TextStyle(fontSize: 10))),
                  Tab(icon: Icon(Icons.location_on), child: Text('Geo', style: TextStyle(fontSize: 10))),
                  Tab(icon: Icon(Icons.inventory_2_outlined), child: Text('Items', style: TextStyle(fontSize: 10))),
                  Tab(icon: Icon(Icons.hub_outlined), child: Text('Flow', style: TextStyle(fontSize: 10))),
                  // 2. NEUEN TAB "KARTE" HINZUFÜGEN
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
                // 3. AdminMapView HIER HINZUFÜGEN
                const AdminMapView(),
              ],
            ),
          ),
        );
      }),
    );
  }
}