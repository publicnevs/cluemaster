import 'package:clue_master/features/clue/gps_navigation_screen.dart';
import 'package:clue_master/features/clue/path_direction_screen.dart';
import 'package:flutter/material.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/features/clue/widgets/riddle_display_widget.dart';
import 'package:clue_master/features/shared/media_widgets.dart';

/// Ein Bildschirm zum Testen einer einzelnen Station ([Clue]) in Isolation.
///
/// Dieser Bildschirm ermöglicht es Administratoren, das Verhalten einer Station
/// zu überprüfen, einschließlich der Anzeige von Medien, der Interaktion mit
/// Rätseln und der Navigation zur nächsten Station.
class ClueTestScreen extends StatefulWidget {
  /// Die gesamte Jagd, zu der die Station gehört.
  final Hunt hunt;
  /// Die spezifische Station, die getestet werden soll.
  final Clue clue;

  /// Erstellt eine Instanz von [ClueTestScreen].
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
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  /// Navigiert zur nächsten Station, falls eine definiert ist.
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

  /// Markiert das Rätsel als gelöst.
  void _solveRiddle() {
    if (!mounted) return;
    setState(() {
      _isSolved = true;
    });
  }

  /// Startet den GPS-Navigationsbildschirm.
  void _startGpsNavigation() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => GpsNavigationScreen(clue: widget.clue)),
    );
    if (result == true) _solveRiddle();
  }

  /// Startet den Bildschirm für die Wegbeschreibung.
  void _startPathDirectionNavigation() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PathDirectionScreen(clue: widget.clue)),
    );
    if (result == true) _solveRiddle();
  }

  /// Verarbeitet die Entscheidung des Spielers bei einem Entscheidungsrätsel.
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
            buildMediaWidgetForClue(hunt: widget.hunt, clue: widget.clue),
            const SizedBox(height: 16),
            if (widget.clue.isRiddle && !_isSolved)
              RiddleDisplayWidget(
                clue: widget.clue,
                answerController: _answerController,
                errorMessage: _errorMessage,
                onCheckAnswer: _checkAnswer,
                onStartGpsNavigation: _startGpsNavigation,
                onStartPathDirectionNavigation: _startPathDirectionNavigation,
                onMakeDecision: _makeDecision,
                triggeredGeofenceIds: const {},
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

  /// Überprüft die Antwort des Spielers für ein Rätsel.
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

