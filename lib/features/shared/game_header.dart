// lib/features/shared/game_header.dart

import 'package:flutter/material.dart';
import 'package:clue_master/core/services/sound_service.dart';
import 'package:provider/provider.dart';
import 'package:clue_master/core/theme/theme_provider.dart';

import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/models/clue.dart'; // NEUER IMPORT
import '../home/home_screen.dart';
import '../clue/clue_list_screen.dart';
import '../inventory/inventory_screen.dart';
import '../notebook/notebook_screen.dart';
import '../admin/admin_login_screen.dart';
import '../home/hunt_selection_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../clue/clue_detail_screen.dart'; // NEUER IMPORT

class GameHeader extends StatelessWidget implements PreferredSizeWidget {
  final Hunt hunt;
  final HuntProgress huntProgress;
  final Duration elapsedTime;
  final VoidCallback? onSkipRiddle;
  final bool isLocationTrackingActive;
  final bool isHintAvailable;
  final VoidCallback? onShowHint;

  const GameHeader({
    super.key,
    required this.hunt,
    required this.huntProgress,
    required this.elapsedTime,
    this.onSkipRiddle,
    required this.isLocationTrackingActive,
    this.isHintAvailable = false,
    this.onShowHint,
  });

  @override
  Widget build(BuildContext context) {
    final soundService = SoundService();
    final totalClues = hunt.clues.length;
    final viewedClues = hunt.clues.values.where((c) => c.hasBeenViewed).length;
    final int itemCount = huntProgress.collectedItemIds.length;
    String displayTime;
    Color timeColor = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white;

    if (hunt.targetTimeInMinutes != null) {
      final targetDuration = Duration(minutes: hunt.targetTimeInMinutes!);
      final remainingDuration = targetDuration - elapsedTime;
      if (remainingDuration.isNegative) {
        final overshootDuration = elapsedTime - targetDuration;
        displayTime = '-${overshootDuration.inHours.toString().padLeft(2, '0')}:${(overshootDuration.inMinutes % 60).toString().padLeft(2, '0')}:${(overshootDuration.inSeconds % 60).toString().padLeft(2, '0')}';
        timeColor = Colors.redAccent;
      } else {
        displayTime = '${remainingDuration.inHours.toString().padLeft(2, '0')}:${(remainingDuration.inMinutes % 60).toString().padLeft(2, '0')}:${(remainingDuration.inSeconds % 60).toString().padLeft(2, '0')}';
      }
    } else {
      displayTime = '${elapsedTime.inHours.toString().padLeft(2, '0')}:${(elapsedTime.inMinutes % 60).toString().padLeft(2, '0')}:${(elapsedTime.inSeconds % 60).toString().padLeft(2, '0')}';
    }

    final double progressValue = totalClues > 0 ? viewedClues / totalClues : 0.0;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          hunt.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'SpecialElite',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '($viewedClues / $totalClues)',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'SpecialElite',
                          color: Theme.of(context).colorScheme.onSurface.withAlpha(180),
                        ),
                      )
                    ],
                  ),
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
                backgroundColor: Theme.of(context).colorScheme.surface.withAlpha(70),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                minHeight: 2,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildStatusElement(
                      icon: Icons.timer_outlined,
                      text: displayTime,
                      textColor: timeColor,
                    ),
                  ),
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

  Widget _buildStatusElement({required IconData icon, required String text, Color? textColor}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: textColor,
              fontFamily: 'SpecialElite',
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildHintButton(BuildContext context, SoundService soundService) {
    final bool canShowHint = isHintAvailable && onShowHint != null;

    return IconButton(
      icon: Icon(
        Icons.radio,
        color: canShowHint ? Colors.amber : Colors.white38,
      ),
      tooltip: canShowHint ? 'Funkgerät: Hilfe verfügbar' : 'Funkgerät: Kein Signal',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      onPressed: canShowHint
          ? () {
              soundService.playSound(SoundEffect.buttonClick);
              onShowHint!();
            }
          : null,
    );
  }

  Widget _buildNotebookButton(BuildContext context, SoundService soundService) {
    return IconButton(
      icon: const Icon(Icons.menu_book_outlined),
      tooltip: 'Missions-Logbuch',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      onPressed: () {
        soundService.playSound(SoundEffect.buttonClick);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NotebookScreen(
              hunt: hunt,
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
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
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
      tooltip: 'Menü öffnen',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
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
          title: const Text('Menü', style: TextStyle(fontFamily: 'SpecialElite')),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.pin_outlined),
                  title: const Text('Code eingeben'),
                  onTap: () {
                    soundService.playSound(SoundEffect.buttonClick);
                    Navigator.of(dialogContext).pop();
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
                // NEU: Bedingter Menüeintrag für "Zurück zur letzten Station"
                if (huntProgress.lastViewedClueCode != null)
                  ListTile(
                    leading: const Icon(Icons.replay_outlined, color: Colors.amber),
                    title: const Text('Zur letzten Station'),
                    onTap: () {
                      soundService.playSound(SoundEffect.buttonClick);
                      Navigator.of(dialogContext).pop();
                      final lastClueCode = huntProgress.lastViewedClueCode!;
                      final clue = hunt.clues[lastClueCode];
                      if (clue != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ClueDetailScreen(
                              hunt: hunt,
                              clue: clue,
                              huntProgress: huntProgress,
                              isLocationTrackingActive: isLocationTrackingActive,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                if (hunt.showDashboard)
                  ListTile(
                    leading: const Icon(Icons.dashboard),
                    title: const Text('Dashboard'),
                    onTap: () {
                      soundService.playSound(SoundEffect.buttonClick);
                      Navigator.of(dialogContext).pop();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DashboardScreen()),
                      );
                    },
                  ),
                if (hunt.allowRiddleSkips && onSkipRiddle != null) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.next_plan_outlined, color: Colors.orangeAccent),
                    title: const Text('Rätsel überspringen'),
                    onTap: () {
                      soundService.playSound(SoundEffect.buttonClick);
                      Navigator.of(dialogContext).pop();
                      onSkipRiddle?.call();
                    },
                  ),
                ],
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: const Text('Admin'),
                  onTap: () {
                    soundService.playSound(SoundEffect.buttonClick);
                    Navigator.of(dialogContext).pop();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminLoginScreen(targetHuntName: hunt.name),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.view_list_outlined),
                  title: const Text('Zurück zur Missionsauswahl'),
                  onTap: () {
                    soundService.playSound(SoundEffect.buttonClick);
                    Navigator.of(dialogContext).pop();
                    Provider.of<ThemeProvider>(context, listen: false).clearMissionTheme();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HuntSelectionScreen(),
                      ),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Schließen'),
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

