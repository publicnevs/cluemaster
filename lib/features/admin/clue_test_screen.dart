import 'package:clue_master/features/clue/gps_navigation_screen.dart';
import 'package:clue_master/features/clue/path_direction_screen.dart';
import 'package:flutter/material.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/models/hunt_progress.dart';
import 'package:clue_master/features/clue/widgets/riddle_display_widget.dart';
import 'package:clue_master/features/shared/media_widgets.dart';

class ClueTestScreen extends StatefulWidget {
  final Hunt hunt;
  final Clue clue;

  const ClueTestScreen({
    super.key,
    required this.hunt,
    required this.clue,
  });

  @override
  State<ClueTestScreen> createState() => _ClueTestScreenState();
}

class _ClueTestScreenState extends State<ClueTestScreen> {
  bool _isSolved = false;
  String? _errorMessage;
  final _answerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Create a dummy HuntProgress for testing.
    // Give all items to the user for testing purposes.
    // _huntProgress = HuntProgress(
    //   huntName: widget.hunt.name,
    //   startTime: DateTime.now(),
    //   collectedItemIds: widget.hunt.items.keys.toSet(),
    // );
     @override
void initState() {
  super.initState();
  // Die Zeile "_isSolved = widget.clue.solved;" wurde entfernt.
  // _isSolved startet jetzt immer mit dem Standardwert 'false'.
}
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _goToNextClue({String? nextClueCode}) {
    final code = nextClueCode ?? widget.clue.nextClueCode;
    if (code != null && code.isNotEmpty) {
      final nextClue = widget.hunt.clues[code];
      if (nextClue != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ClueTestScreen(
              hunt: widget.hunt,
              clue: nextClue,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Nächste Station "$code" nicht gefunden.')),
        );
      }
    }
  }

  void _solveRiddle() {
    if (!mounted) return;
    setState(() {
      _isSolved = true;
    });
  }

  void _startGpsNavigation() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => GpsNavigationScreen(clue: widget.clue)),
    );
    if (result == true) _solveRiddle();
  }

  void _startPathDirectionNavigation() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PathDirectionScreen(clue: widget.clue)),
    );
    if (result == true) _solveRiddle();
  }

  void _makeDecision(int choiceIndex) {
    if (widget.clue.decisionNextClueCodes != null && widget.clue.decisionNextClueCodes!.length > choiceIndex) {
      final nextClueCode = widget.clue.decisionNextClueCodes![choiceIndex];
      _goToNextClue(nextClueCode: nextClueCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Test: ${widget.clue.name ?? widget.clue.code}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            buildMediaWidgetForClue(clue: widget.clue),
            const SizedBox(height: 16),
            if (widget.clue.isRiddle && !_isSolved)
              RiddleDisplayWidget(
                clue: widget.clue,
                answerController: _answerController,
                errorMessage: _errorMessage,
                onCheckAnswer: _checkAnswer,
                hint1Triggered: false,
                hint2Triggered: false,
                isHint2ButtonVisible: false,
                onShowHint: (level) {},
                onStartGpsNavigation: _startGpsNavigation,
                onStartPathDirectionNavigation: _startPathDirectionNavigation,
                onMakeDecision: _makeDecision,
                triggeredGeofenceIds: const {}, // For testing, no triggered geofences initially
                allGeofenceTriggers: widget.hunt.geofenceTriggers,
              ),
            if (_isSolved)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Column(
                  children: [
                    Text(
                      widget.clue.rewardText ?? 'Rätsel gelöst!',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    if (widget.clue.nextClueCode != null && widget.clue.nextClueCode!.isNotEmpty)
                      ElevatedButton(
                        onPressed:() => _goToNextClue(),
                        child: const Text('Nächste Station testen'),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Test beenden'),
        ),
      ),
    );
  }

  void _checkAnswer({String? userAnswer, bool? isPatternCorrect}) {
    bool isCorrect = false;
    if (isPatternCorrect != null) {
      isCorrect = isPatternCorrect;
    } else {
      final correctAnswer = widget.clue.answer?.trim().toLowerCase();
      final providedAnswer = (userAnswer ?? _answerController.text).trim().toLowerCase();
      isCorrect = (correctAnswer == providedAnswer);
    }

    if (isCorrect) {
      _solveRiddle();
    } else {
      setState(() {
        _errorMessage = 'Leider falsch. Versuch es nochmal!';
      });
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _errorMessage = null;
          });
        }
      });
    }
  }
}
