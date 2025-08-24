// lib/features/admin/admin_dashboard_screen.dart

import 'package:flutter/material.dart';

import '../../data/models/hunt.dart';
import '../../data/repositories/hunt_repository.dart';
import 'admin_hunt_settings_screen.dart';
import 'admin_mission_control_screen.dart';
import 'stations_tab_view.dart'; // Import the new tab view

class AdminDashboardScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminDashboardScreen({super.key, required this.hunt});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _huntRepository = HuntRepository();
  late Hunt _currentHunt;

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Refreshes the hunt data from storage and rebuilds the UI.
  /// This method is passed as a callback to child widgets that can modify hunt data.
  Future<void> _refreshHunt() async {
    final allHunts = await _huntRepository.loadHunts();
    if (mounted) {
      final updatedHunt = allHunts.firstWhere(
        (h) => h.name == _currentHunt.name,
        orElse: () => _currentHunt, // Fallback to current hunt if not found
      );
      setState(() {
        _currentHunt = updatedHunt;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Editor: ${_currentHunt.name}'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.settings_outlined), text: 'Mission'),
            Tab(icon: Icon(Icons.list_alt_outlined), text: 'Stationen'),
            Tab(icon: Icon(Icons.hub_outlined), text: 'Flow'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Mission Settings
          AdminHuntSettingsScreen(
            hunt: _currentHunt,
            existingHuntNames: const [], // Simplified for this view
            onHuntSaved: () {
              // When settings are saved, refresh the entire dashboard
              _refreshHunt();
            },
          ),

          // Tab 2: Stations (Card Editor)
          StationsTabView(
            hunt: _currentHunt,
            onHuntUpdated: _refreshHunt, // Pass the refresh callback
          ),

          // Tab 3: Flow (Visual Graph)
          AdminMissionControlScreen(hunt: _currentHunt),
        ],
      ),
    );
  }
}
