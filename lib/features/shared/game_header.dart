// lib/features/shared/game_header.dart

import 'package:flutter/material.dart';
import 'package:clue_master/core/services/sound_service.dart';

import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../home/home_screen.dart';
import '../clue/clue_list_screen.dart';
import '../inventory/inventory_screen.dart';
import 'notebook_screen.dart';
import '../admin/admin_login_screen.dart';
import '../home/hunt_selection_screen.dart';
import '../dashboard/dashboard_screen.dart';

class GameHeader extends StatelessWidget implements PreferredSizeWidget {
  final Hunt hunt;
  final HuntProgress huntProgress;
  final Duration elapsedTime;
  final VoidCallback? onSkipRiddle;
  
  final bool isLocationTrackingActive;

  const GameHeader({
    super.key,
    required this.hunt,
    required this.huntProgress,
    required this.elapsedTime,
    this.onSkipRiddle,
    required this.isLocationTrackingActive,
  });

  @override
  Widget build(BuildContext context) {
    final soundService = SoundService();
    final totalClues = hunt.clues.length;
    final viewedClues = hunt.clues.values.where((c) => c.hasBeenViewed).length;
    final int itemCount = huntProgress.collectedItemIds.length;
    String displayTime;
    Color timeColor = Colors.white;

    if (hunt.targetTimeInMinutes != null) {
      final targetDuration = Duration(minutes: hunt.targetTimeInMinutes!);
      final remainingDuration = targetDuration - elapsedTime;
      if (remainingDuration.isNegative) {
        final overshootDuration = elapsedTime - targetDuration;
        displayTime = '-${overshootDuration.inHours.toString().padLeft(2, '0')}:${(overshootDuration.inMinutes % 60).toString().padLeft(2, '0')}:${(overshootDuration.inSeconds % 60).toString().padLeft(2, '0')}';
        timeColor = Colors.redAccent;
      } else {
        displayTime = '${remainingDuration.inHours.toString().padLeft(2, '0')}:${(remainingDuration.inMinutes % 60).toString().padLeft(2, '0')}:${(remainingDuration.inSeconds % 60).toString().padLeft(2, '0')}';
        timeColor = Colors.white;
      }
    } else {
      displayTime = '${elapsedTime.inHours.toString().padLeft(2, '0')}:${(elapsedTime.inMinutes % 60).toString().padLeft(2, '0')}:${(elapsedTime.inSeconds % 60).toString().padLeft(2, '0')}';
      timeColor = Colors.white;
    }

    final double progressValue = totalClues > 0 ? viewedClues / totalClues : 0.0;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.black.withOpacity(0.8),
      elevation: 0,
      flexibleSpace: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  // Centered Title
                  Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: Text(
                      hunt.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'SpecialElite',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // GPS Indicator aligned to the left
                  if (isLocationTrackingActive)
                    Positioned(
                      left: 0,
                      child: _buildGpsIndicator(isLocationTrackingActive),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progressValue,
                backgroundColor: Colors.grey[800],
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                minHeight: 2,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // Sorgt für die Trennung von links & rechts
                children: [
                  // KORREKTUR 1: Linke Seite in eine eigene flexible Row gruppieren
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: _buildStatusElement(
                            icon: Icons.timer_outlined,
                            text: displayTime,
                            textColor: timeColor,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Flexible(
                          child: _buildStatusElement(
                            icon: Icons.flag_outlined,
                            text: '$viewedClues / $totalClues',
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Rechte Seite bleibt wie sie ist
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildNotebookButton(context, soundService),
                      _buildInventoryButton(context, itemCount, soundService),
                      _buildMenuButton(context, soundService),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGpsIndicator(bool isActive) {
    return Tooltip(
      message: isActive ? 'Geofence-Ortung aktiv' : 'Geofence-Ortung inaktiv',
      child: Icon(
        Icons.satellite_alt_outlined,
        color: isActive ? Colors.greenAccent : Colors.white38,
        size: 18,
      ),
    );
  }

  Widget _buildStatusElement({required IconData icon, required String text, Color textColor = Colors.white}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: textColor,
            fontFamily: 'SpecialElite',
          ),
        ),
      ],
    );
  }

  Widget _buildNotebookButton(BuildContext context, SoundService soundService) {
    return IconButton(
      icon: const Icon(Icons.edit_note_outlined, color: Colors.amber),
      tooltip: 'Notizbuch',
      padding: EdgeInsets.zero, // Reduced padding
      constraints: BoxConstraints.tightFor(width: 40, height: 40), // Fixed size
      onPressed: () {
        soundService.playSound(SoundEffect.buttonClick);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NotebookScreen(
              huntProgress: huntProgress,
            ),
          ),
        );
      },
    );
  }

  Widget _buildInventoryButton(BuildContext context, int itemCount, SoundService soundService) {
    return Badge(
      label: Text(itemCount.toString()),
      isLabelVisible: itemCount > 0,
      backgroundColor: Colors.blueAccent,
      textColor: Colors.white,
      smallSize: 10,
      offset: const Offset(2, -4),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        icon: const Icon(Icons.backpack_outlined),
        tooltip: 'Inventar',
        padding: EdgeInsets.zero, // Reduced padding
        constraints: BoxConstraints.tightFor(width: 40, height: 40), // Fixed size
        onPressed: () {
          soundService.playSound(SoundEffect.buttonClick);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => InventoryScreen(
                hunt: hunt,
                huntProgress: huntProgress,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, SoundService soundService) {
    return IconButton(
      icon: const Icon(Icons.menu, size: 20),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      tooltip: 'Menü öffnen',
      onPressed: () {
        soundService.playSound(SoundEffect.buttonClick);
        _showMenuDialog(context, soundService);
      },
    );
  }

  void _showMenuDialog(BuildContext context, SoundService soundService) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Menü', style: TextStyle(color: Colors.white, fontFamily: 'SpecialElite')),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.pin_outlined, color: Colors.white70),
                  title: const Text('Code eingeben', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    soundService.playSound(SoundEffect.buttonClick);
                    Navigator.of(dialogContext).pop(); // Close dialog
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        settings: const RouteSettings(name: HomeScreen.routeName),
                        builder: (context) => HomeScreen(
                          hunt: hunt,
                          huntProgress: huntProgress,
                        ),
                      ),
                      (Route<dynamic> route) => route.isFirst,
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.list_alt_outlined, color: Colors.white70),
                  title: const Text('Logbuch', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    soundService.playSound(SoundEffect.buttonClick);
                    Navigator.of(dialogContext).pop(); // Close dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ClueListScreen(
                          hunt: hunt,
                          huntProgress: huntProgress,
                          isLocationTrackingActive: isLocationTrackingActive,
                        ),
                      ),
                    );
                  },
                ),
                if (hunt.showDashboard)
                  ListTile(
                    leading: const Icon(Icons.dashboard, color: Colors.white70),
                    title: const Text('Dashboard', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      soundService.playSound(SoundEffect.buttonClick);
                      Navigator.of(dialogContext).pop(); // Close dialog
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => DashboardScreen()),
                      );
                    },
                  ),
                if (hunt.allowRiddleSkips && onSkipRiddle != null) ...[
                  const Divider(color: Colors.white24),
                  ListTile(
                    leading: const Icon(Icons.next_plan_outlined, color: Colors.orangeAccent),
                    title: const Text('Rätsel überspringen', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      soundService.playSound(SoundEffect.buttonClick);
                      Navigator.of(dialogContext).pop(); // Close dialog
                      onSkipRiddle?.call();
                    },
                  ),
                ],
                const Divider(color: Colors.white24),
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined, color: Colors.white70),
                  title: const Text('Admin', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    soundService.playSound(SoundEffect.buttonClick);
                    Navigator.of(dialogContext).pop(); // Close dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminLoginScreen(targetHuntName: hunt.name),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.view_list_outlined, color: Colors.white70),
                  title: const Text('Zurück zur Missionsauswahl', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    soundService.playSound(SoundEffect.buttonClick);
                    Navigator.of(dialogContext).pop(); // Close dialog
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HuntSelectionScreen(),
                      ),
                      (route) => false, // Remove all previous routes
                    );
                  },
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Schließen', style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(100.0);
}