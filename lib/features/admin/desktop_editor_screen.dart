import 'package:flutter/material.dart';

class DesktopEditorScreen extends StatelessWidget {
  const DesktopEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ClueMaster - Mission Editor (Desktop)'),
      ),
      body: Row(
        children: [
          // Panel 1: Missionsliste (schmal)
          Expanded(
            flex: 2, // Nimmt 2/10 der Breite ein
            child: Container(color: Colors.grey[800], child: _buildMissionListPanel()),
          ),
          const VerticalDivider(width: 1),

          // Panel 2, 3 & 4: Briefing, Stationen, Editor (mittel)
          Expanded(
            flex: 5, // Nimmt 5/10 der Breite ein
            child: Column(
              children: [
                // Panel 2: Briefing
                Expanded(flex: 2, child: Container(color: Colors.grey[850], child: _buildBriefingPanel())),
                const Divider(height: 1),
                // Panel 3 & 4: Stationen und Editor
                Expanded(
                  flex: 8,
                  child: Row(
                    children: [
                      // Panel 3: Stationsliste
                      Expanded(flex: 2, child: Container(color: Colors.grey[800], child: _buildStationsListPanel())),
                      const VerticalDivider(width: 1),
                      // Panel 4: Haupt-Editor
                      Expanded(flex: 5, child: _buildMainEditorPanel()),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),

          // Panel 5: Karte und Flow (rechts)
          Expanded(
            flex: 3, // Nimmt 3/10 der Breite ein
            child: Column(
              children: [
                Expanded(child: _buildMapPanel()),
                const Divider(height: 1),
                Expanded(child: _buildFlowPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Platzhalter-Methoden, die später mit Leben gefüllt werden
  Widget _buildMissionListPanel() => const Center(child: Text('Missionsliste'));
  Widget _buildBriefingPanel() => const Center(child: Text('Briefing-Ansicht'));
  Widget _buildStationsListPanel() => const Center(child: Text('Stationsliste'));
  Widget _buildMainEditorPanel() => const Center(child: Text('Editor für Station/Geofence'));
  Widget _buildMapPanel() => const Center(child: Text('Kartenansicht'));
  Widget _buildFlowPanel() => const Center(child: Text('Flow-Ansicht'));
}