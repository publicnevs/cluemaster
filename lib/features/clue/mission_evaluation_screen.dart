// lib/features/clue/mission_evaluation_screen.dart
import 'credits_screen.dart';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';

import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/clue.dart'; // KORREKTUR: Fehlender Import hinzugefügt

class MissionEvaluationScreen extends StatefulWidget {
  final Hunt hunt;
  final HuntProgress progress;

  const MissionEvaluationScreen({
    super.key,
    required this.hunt,
    required this.progress,
  });

  @override
  State<MissionEvaluationScreen> createState() => _MissionEvaluationScreenState();
}

class _MissionEvaluationScreenState extends State<MissionEvaluationScreen> {
  late ConfettiController _confettiController;
  final ClueService _clueService = ClueService();
  late double _score;
  late String _scoreExplanation;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 10));
    _calculateAndSaveScore();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _calculateAndSaveScore() async {
    double score = 100.0;
    List<String> deductions = [];

    // Abzug für genutzte Hinweise
    final hintDeduction = widget.progress.hintsUsed * 5.0;
    if (hintDeduction > 0) {
      score -= hintDeduction;
      deductions.add('Hinweise: -${hintDeduction.toInt()}%');
    }

    // HINZUGEFÜGT: Abzug für übersprungene Rätsel
    final skipDeduction = widget.progress.skippedRiddlesCount * 15.0;
    if (skipDeduction > 0) {
      score -= skipDeduction;
      deductions.add('Übersprungen: -${skipDeduction.toInt()}%');
    }

    // Abzug für Zeitüberschreitung
    final targetTime = widget.hunt.targetTimeInMinutes;
    if (targetTime != null && targetTime > 0) {
      final actualDurationInMinutes = widget.progress.duration.inMinutes;

      if (actualDurationInMinutes > targetTime) {
        final overtimePercentage = (actualDurationInMinutes / targetTime) - 1.0;

        if (overtimePercentage >= 0.20) {
          score -= 20;
          deductions.add('Zeit: -20%');
        } else if (overtimePercentage >= 0.10) {
          score -= 10;
          deductions.add('Zeit: -10%');
        }
      }
    }

    _score = max(0, score);

    if (deductions.isEmpty) {
      _scoreExplanation = 'Perfekte Runde!';
    } else {
      _scoreExplanation = 'Basis: 100% | ${deductions.join(' | ')}';
    }

    if (_score >= 80) {
      _confettiController.play();
    }

    await _clueService.saveHuntProgressToHistory(widget.progress);
    
    final ongoingProgress = await _clueService.loadOngoingProgress();
    ongoingProgress.remove(widget.hunt.name);
    await _clueService.saveOngoingProgress(ongoingProgress);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }
  
  String _formatDistance(double meters) {
    if (meters < 10) {
      return "0 m";
    }
    if (meters < 1000) {
      return '${meters.toInt()} m';
    } else {
      final kilometers = meters / 1000;
      return '${kilometers.toStringAsFixed(1)} km';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'MISSION ERFOLGREICH!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.hunt.clues.values.firstWhere((c) => c.isFinalClue, orElse: () => Clue(code: '', type: 'text', content: 'Du hast es geschafft!')).rewardText ??
                          'Du hast es geschafft!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Divider(height: 48, thickness: 1),
                    Text(
                      'DEINE AUSWERTUNG',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    _buildStatRow(
                      icon: Icons.timer,
                      label: 'Deine Zeit',
                      value: _formatDuration(widget.progress.duration),
                    ),
                    if (widget.hunt.targetTimeInMinutes != null) ...[
                      const SizedBox(height: 12),
                      _buildStatRow(
                        icon: Icons.flag_outlined,
                        label: 'Zielzeit',
                        value: _formatDuration(Duration(minutes: widget.hunt.targetTimeInMinutes!)),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.directions_walk,
                      label: 'Distanz',
                      value: _formatDistance(widget.progress.distanceWalkedInMeters),
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.error_outline,
                      label: 'Fehlversuche',
                      value: widget.progress.failedAttempts.toString(),
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.lightbulb_outline,
                      label: 'Genutzte Hinweise',
                      value: widget.progress.hintsUsed.toString(),
                    ),
                    // HINZUGEFÜGT: Zeigt die Anzahl der übersprungenen Rätsel an
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.next_plan_outlined,
                      label: 'Übersprungene Rätsel',
                      value: widget.progress.skippedRiddlesCount.toString(),
                      iconColor: Colors.orangeAccent,
                    ),
                    const Divider(height: 48, thickness: 1),
                    Text(
                      'GESAMT-SCORE:',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_score.toInt()}%',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _scoreExplanation,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 48),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const CreditsScreen()),
                        );
                      },
                      child: const Text('Mission beenden', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow({required IconData icon, required String label, required String value, Color? iconColor}) {
    return Row(
      children: [
        Icon(icon, color: iconColor ?? Colors.white70, size: 24),
        const SizedBox(width: 16),
        Text(label, style: const TextStyle(fontSize: 18)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ],
    );
  }
}
/