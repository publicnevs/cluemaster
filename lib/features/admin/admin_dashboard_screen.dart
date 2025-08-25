// lib/features/admin/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/hunt.dart';
import 'admin_hunt_settings_screen.dart';
import 'admin_mission_control_screen.dart';
import 'state/hunt_provider.dart';
import 'package:clue_master/features/admin/items/admin_item_manager_screen.dart';
import 'stations_tab_view.dart';
import 'admin_geofence_list_screen.dart'; // New import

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
    _tabController = TabController(length: 5, vsync: this); // Length changed to 5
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
        return Scaffold(
          appBar: AppBar(
            title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mission Editor',
            style: TextStyle(fontSize: 20), // Adjust font size as needed
          ),
          Text(
            huntProvider.hunt.name,
            style: TextStyle(fontSize: 12), // Smaller font size for mission name
          ),
        ],
      ),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.settings_outlined), child: Text('Mis.', style: TextStyle(fontSize: 10))), // Smaller font
                Tab(icon: Icon(Icons.list_alt_outlined), child: Text('Station', style: TextStyle(fontSize: 10))), // Smaller font
                Tab(icon: Icon(Icons.location_on), child: Text('Geo', style: TextStyle(fontSize: 10))), // New tab with smaller font
                Tab(icon: Icon(Icons.inventory_2_outlined), child: Text('Items', style: TextStyle(fontSize: 10))), // Smaller font
                Tab(icon: Icon(Icons.hub_outlined), child: Text('Flow', style: TextStyle(fontSize: 10))), // Smaller font
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              const AdminHuntSettingsScreen(),
              const StationsTabView(),
              AdminGeofenceListScreen(hunt: huntProvider.hunt), // Replaced with actual screen
              AdminItemManagerScreen(hunt: huntProvider.hunt),
              const AdminMissionControlScreen(),
            ],
          ),
        );
      }),
    );
  }
}////