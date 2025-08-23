// lib/features/clue/clue_detail_screen.dart

import 'dart:async';
import 'package:clue_master/features/clue/gps_navigation_screen.dart';
import 'package:clue_master/features/clue/path_direction_screen.dart';
import 'package:clue_master/features/shared/game_header.dart';
import 'package:clue_master/features/shared/widgets/pattern_trace_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:vibration/vibration.dart';
import 'package:clue_master/features/clue/mission_evaluation_screen.dart';

import '../../core/services/clue_service.dart';
import '../../core/services/sound_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/models/item.dart';
import '../shared/media_widgets.dart';

class ClueDetailScreen extends StatefulWidget {
  final Hunt hunt;
  final Clue clue;
  final HuntProgress huntProgress;

  const ClueDetailScreen({
    super.key,
    required this.hunt,
    required this.clue,
    required this.huntProgress,
  });

  @override
  State<ClueDetailScreen> createState() => _ClueDetailScreenState();
}

class _ClueDetailScreenState extends State<ClueDetailScreen> {
  final _answerController = TextEditingController();
  final _clueService = ClueService();
  final _scrollController = ScrollController();
  final _soundService = SoundService();

  Map<String, Item> _allAvailableItems = {};
  bool _isSolved = false;
  String? _errorMessage;
  bool _contentVisible = false;
  int _localFailedAttempts = 0;
  
  bool _hint1Triggered = false;
  bool _hint2Triggered = false;
  Timer? _hint2Timer;
  bool _isHint2ButtonVisible = false;

  Timer? _stopwatchTimer;
  Duration _elapsedDuration = Duration.zero;
  bool _hasAccess = false;

  late String _currentContent;
  late String _currentContentType;
  String? _currentDescription;
  late List<ItemInteraction> _itemInteractions;

  bool get _isInteractionPending => widget.clue.type == 'image' && _itemInteractions.any((i) => !i.hasBeenUsed);

  @override
  void initState() {
    super.initState();
    _loadAllItems();
    _checkAccess();
    
    _currentContent = widget.clue.content;
    _currentContentType = widget.clue.type;
    _currentDescription = widget.clue.description;
    _itemInteractions = widget.clue.itemInteractions.map((i) => ItemInteraction.fromJson(i.toJson())).toList();
    _isSolved = widget.clue.solved && !widget.clue.isDecisionRiddle;

    if (_hasAccess && !widget.clue.hasBeenViewed) {
      widget.clue.hasBeenViewed = true;
      widget.clue.viewedTimestamp = DateTime.now();
      _saveHuntProgressInHuntFile(widget.clue);
    }

    _startStopwatch();

    Timer(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _contentVisible = true);
    });
  }

  @override
  void dispose() {
    _answerController.dispose();
    _scrollController.dispose();
    _soundService.dispose();
    _stopwatchTimer?.cancel();
    _hint2Timer?.cancel();
    super.dispose();
  }

  Future<void> _loadAllItems() async {
    final globalItems = await _clueService.loadGlobalItems();
    final huntItems = widget.hunt.items;
    final allItemsMap = Map<String, Item>.from(huntItems);
    for (var gItem in globalItems) {
      allItemsMap.putIfAbsent(gItem.id, () => gItem);
    }
    if (mounted) {
      setState(() {
        _allAvailableItems = allItemsMap;
      });
    }
  }

  void _checkAccess() {
    final requiredItemId = widget.clue.requiredItemId;
    if (requiredItemId == null || requiredItemId.isEmpty) {
      _hasAccess = true;
      return;
    }
    _hasAccess = widget.huntProgress.collectedItemIds.contains(requiredItemId);
  }

  void _startStopwatch() {
    if (widget.huntProgress.startTime == null || _stopwatchTimer?.isActive == true) return;
    _elapsedDuration = widget.huntProgress.duration;
    _stopwatchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final duration = widget.huntProgress.duration;
      if (mounted) {
        setState(() {
          _elapsedDuration = duration;
        });
      }
    });
  }

  Future<void> _saveHuntProgressInHuntFile(Clue clueToSave) async {
    final allHunts = await _clueService.loadHunts();
    final huntIndex = allHunts.indexWhere((h) => h.name == widget.hunt.name);
    if (huntIndex != -1) {
      final clueKey = clueToSave.code;
      if (allHunts[huntIndex].clues.containsKey(clueKey)) {
        clueToSave.itemInteractions.clear();
        clueToSave.itemInteractions.addAll(_itemInteractions);
        allHunts[huntIndex].clues[clueKey] = clueToSave;
        await _clueService.saveHunts(allHunts);
      }
    }
  }

  Future<void> _useItem(String itemId) async {
    final interactionIndex = _itemInteractions.indexWhere((i) => i.itemId == itemId);

    if (interactionIndex == -1) {
      _soundService.playSound(SoundEffect.failure);
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Das hat keine Wirkung.')),
        );
      }
      return;
    }

    final interaction = _itemInteractions[interactionIndex];

    if (interaction.hasBeenUsed) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Das hast du bereits erfolgreich benutzt.')),
        );
      }
      return;
    }

    if (interaction.successContent.isNotEmpty) {
      _soundService.playSound(SoundEffect.success);
      Vibration.vibrate(duration: 100);

      setState(() {
        _currentContent = interaction.successContent;
        _currentContentType = interaction.successContentType;
        _currentDescription = interaction.successDescription ?? _currentDescription;
        interaction.hasBeenUsed = true; 
        _isSolved = true;
      });
      
      await _saveHuntProgressInHuntFile(widget.clue);
    } 
    else {
      _soundService.playSound(SoundEffect.failure);
      Vibration.vibrate(pattern: [0, 150, 80, 150]);
      
      final message = interaction.failureMessage ?? 'Das hat keine Wirkung.';
      
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.orange[800]),
        );
      }
    }
  }

  void _showItemSelectionDialog() {
    final collectedItems = widget.huntProgress.collectedItemIds
        .map((id) => _allAvailableItems[id])
        .whereType<Item>()
        .toList();

    showModalBottomSheet(
      context: context,
      builder: (context) {
        if (collectedItems.isEmpty) {
          return const SizedBox(
            height: 150,
            child: Center(child: Text('Dein Rucksack ist leer.')),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: collectedItems.length,
          itemBuilder: (context, index) {
            final item = collectedItems[index];
            return InkWell(
              onTap: () {
                Navigator.pop(context); 
                _useItem(item.id);     
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.itemCategory == ItemCategory.REGULAR ? Icons.inventory_2_outlined : Icons.construction, size: 40, color: Colors.white70),
                  const SizedBox(height: 8),
                  Text(item.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // NEU: Die komplette Logik zum Überspringen eines Rätsels
  Future<void> _skipRiddle() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rätsel überspringen?'),
        content: const Text(
            'Bist du sicher? Dies zählt als ein genutzter Hinweis und führt zu erheblichem Punktabzug in der Endauswertung.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ja, überspringen'),
            style: TextButton.styleFrom(foregroundColor: Colors.orangeAccent),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() {
        widget.huntProgress.skippedRiddlesCount++;
      });
      // Wir rufen die normale solve-Methode auf, um den Spielablauf konsistent zu halten
      await _solveRiddle();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // KORREKTUR: Die onSkipRiddle-Funktion wird jetzt an den Header übergeben
      appBar: GameHeader(
        hunt: widget.hunt,
        huntProgress: widget.huntProgress,
        elapsedTime: _elapsedDuration,
        onSkipRiddle: (widget.clue.isRiddle && !_isSolved) ? _skipRiddle : null,
      ),
      body: _hasAccess 
          ? _buildClueContent() 
          : _buildAccessDeniedScreen(),
    );
  }
  
  Widget _buildClueContent() {
    // ... (Diese Methode bleibt unverändert)
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              child: AnimatedOpacity(
                opacity: _contentVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: Column(
                  children: [
                    buildMediaWidgetForClue(
                      clue: Clue(
                        code: widget.clue.code,
                        type: _currentContentType,
                        content: _currentContent,
                        description: _currentDescription,
                        imageEffect: widget.clue.imageEffect,
                        textEffect: widget.clue.textEffect,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (widget.clue.isRiddle || _isInteractionPending) ...[
                      const Divider(height: 24, thickness: 1, color: Colors.white24),
                      if (_isSolved && !widget.clue.isDecisionRiddle)
                        _buildRewardWidget()
                      else
                        widget.clue.isRiddle ? _buildRiddleWidget() : _buildHintSection(),
                    ]
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: _buildBottomButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    // ... (Diese Methode bleibt unverändert)
    if (_isInteractionPending && !_isSolved) {
      return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: _showItemSelectionDialog,
        icon: const Icon(Icons.backpack_outlined),
        label: const Text('Gegenstand benutzen'),
      );
    }

    if ((!widget.clue.isRiddle && !_isInteractionPending) || _isSolved) {
      if (widget.clue.isDecisionRiddle) {
        return const SizedBox.shrink();
      }
      final bool hasNextCode = _isSolved && (widget.clue.nextClueCode?.isNotEmpty ?? false);
      final String buttonText = hasNextCode ? 'Zur nächsten Station' : 'Nächsten Code eingeben';
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: () {
          Vibration.vibrate(duration: 50);
          _soundService.playSound(SoundEffect.buttonClick);
          Navigator.of(context).pop(widget.clue.nextClueCode);
        },
        child: Text(buttonText),
      );
    }
    
    return const SizedBox.shrink();
  }
  
  void _checkAnswer({String? userAnswer, bool? isPatternCorrect}) async {
    // ... (Diese Methode bleibt unverändert)
    bool isCorrect = false;
    if (isPatternCorrect != null) {
      isCorrect = isPatternCorrect;
    } else {
      final correctAnswer = widget.clue.answer?.trim().toLowerCase();
      final providedAnswer = (userAnswer ?? _answerController.text).trim().toLowerCase();
      isCorrect = (correctAnswer == providedAnswer);
    }

    if (isCorrect) {
      await _solveRiddle();
    } else {
      Vibration.vibrate(pattern: [0, 200, 100, 200]);
      _soundService.playSound(SoundEffect.failure);
      setState(() {
        _localFailedAttempts++;
        widget.huntProgress.failedAttempts++;
        _errorMessage = 'Leider falsch. Versuch es nochmal!';
      });

      Timer(const Duration(seconds: 3), () {
        if (mounted) {
          _answerController.clear();
          setState(() => _errorMessage = null);
        }
      });
    }
  }

  void _startPathDirectionNavigation() async {
    // ... (Diese Methode bleibt unverändert)
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PathDirectionScreen(clue: widget.clue),
      ),
    );

    if (result == true) {
      await _solveRiddle();
    }
  }

  void _startGpsNavigation() async {
    // ... (Diese Methode bleibt unverändert)
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => GpsNavigationScreen(clue: widget.clue),
      ),
    );

    if (result == true) {
      await _solveRiddle();
    }
  }

  Future<void> _solveRiddle() async {
    // ... (Diese Methode bleibt unverändert)
    if (!mounted || _isSolved) return;

    Vibration.vibrate(duration: 100);
    _soundService.playSound(SoundEffect.success);

    _awardItemReward();

    widget.clue.solved = true;
    await _saveHuntProgressInHuntFile(widget.clue);

    if (mounted) {
      setState(() {
        _isSolved = true;
      });

      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && _scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
          );
        }
      });
    }

    if (widget.clue.isFinalClue) {
      widget.huntProgress.endTime = DateTime.now();
      _stopwatchTimer?.cancel();

      if (mounted) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => MissionEvaluationScreen(
                  hunt: widget.hunt,
                  progress: widget.huntProgress,
                ),
              ),
            );
          }
        });
      }
    }
  }
  
  Future<void> _makeDecision(int choiceIndex) async {
    // ... (Diese Methode bleibt unverändert)
    if (!mounted) return;

    Vibration.vibrate(duration: 50);
    _soundService.playSound(SoundEffect.buttonClick);
    
    _awardItemReward();

    String? nextCode;
    if (widget.clue.decisionNextClueCodes != null && widget.clue.decisionNextClueCodes!.length > choiceIndex) {
      nextCode = widget.clue.decisionNextClueCodes![choiceIndex];
    }
    
    if (mounted) {
      Navigator.of(context).pop(nextCode);
    }
  }

  void _awardItemReward() {
    // ... (Diese Methode bleibt unverändert)
    final rewardItemId = widget.clue.rewardItemId;
    if (rewardItemId != null && rewardItemId.isNotEmpty) {
      if (widget.huntProgress.collectedItemIds.add(rewardItemId)) {
        final item = _allAvailableItems[rewardItemId];
        final itemName = item?.name ?? 'unbekannter Gegenstand';
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.inventory_2_outlined, color: Colors.amber),
                const SizedBox(width: 8),
                Text('Gegenstand erhalten: $itemName'),
              ],
            ),
            backgroundColor: Colors.green[800],
          ),
        );
      }
    }
  }

  Future<void> _showHintConfirmationDialog(int hintLevel) async {
    // ... (Diese Methode bleibt unverändert)
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hinweis anfordern?'),
        content: const Text(
            'Bist du sicher? Das Anfordern von Hinweisen führt zu Punktabzug in der Endauswertung.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ja, Hinweis anzeigen'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        widget.huntProgress.hintsUsed++;
        if (hintLevel == 1) {
          _hint1Triggered = true;
          if (widget.clue.hint2 != null) {
            _hint2Timer = Timer(const Duration(seconds: 30), () {
              if (mounted) {
                setState(() {
                  _isHint2ButtonVisible = true;
                });
              }
            });
          }
        } else if (hintLevel == 2) {
          _hint2Triggered = true;
        }
      });
    }
  }

  Widget _buildAccessDeniedScreen() {
    // ... (Diese Methode bleibt unverändert)
    final requiredItemId = widget.clue.requiredItemId;
    final requiredItem = _allAvailableItems[requiredItemId];
    final itemName = requiredItem?.name ?? 'einem unbekannten Gegenstand';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 80, color: Colors.red.shade300),
            const SizedBox(height: 16),
            const Text(
              'Zugriff gesperrt',
              style: TextStyle(fontSize: 24, color: Colors.white, fontFamily: 'SpecialElite'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.4),
                children: [
                  const TextSpan(text: 'Du benötigst '),
                  TextSpan(
                    text: itemName,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
                  ),
                  const TextSpan(text: ', um diese Information entschlüsseln zu können. Suche an anderen Orten weiter.'),
                ],
              ),
            ),
            const SizedBox(height: 24),
             ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Zurück zur Code-Eingabe'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardWidget() {
    // ... (Diese Methode bleibt unverändert)
   return Card(
      color: Colors.green.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline,
                color: Colors.greenAccent.withOpacity(0.8), size: 40),
            const SizedBox(height: 12),
            MarkdownBody(
              data: widget.clue.rewardText ?? 'Gut gemacht!',
              styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                  .copyWith(
                      p: const TextStyle(fontSize: 18),
                      textAlign: WrapAlignment.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiddleWidget() {
    // ... (Diese Methode bleibt unverändert)
    switch (widget.clue.riddleType) {
      case RiddleType.PATH_DIRECTION:
        return _buildPathDirectionPrompt();
      case RiddleType.GPS:
        return _buildGpsRiddlePrompt();
      case RiddleType.MULTIPLE_CHOICE:
        return _buildTextualRiddleWidget(isMultipleChoice: true);
      case RiddleType.DECISION:
        return _buildDecisionRiddleWidget();
      case RiddleType.PATTERN_TRACE:
        return _buildPatternTraceRiddleWidget();
      case RiddleType.TEXT:
      default:
        return _buildTextualRiddleWidget(isMultipleChoice: false);
    }
  }

  Widget _buildPathDirectionPrompt() {
    // ... (Diese Methode bleibt unverändert)
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          icon: const Icon(Icons.explore_outlined),
          label: const Text('Schatzkarte ansehen'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            textStyle: const TextStyle(fontSize: 16),
          ),
          onPressed: _startPathDirectionNavigation,
        ),
      ],
    );
  }

  Widget _buildPatternTraceRiddleWidget() {
    // ... (Diese Methode bleibt unverändert)
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        PatternTraceWidget(
          correctPattern: widget.clue.patternAnswer!,
          onPatternSubmitted: (isCorrect) {
            _checkAnswer(isPatternCorrect: isCorrect);
          },
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(_errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 16)),
          ),
        _buildHintSection(),
      ],
    );
  }

  Widget _buildDecisionRiddleWidget() {
    // ... (Diese Methode bleibt unverändert)
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        ...List.generate(widget.clue.options?.length ?? 0, (index) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 4.0),
            child: ElevatedButton(
              onPressed: () => _makeDecision(index),
              child: Text(widget.clue.options![index], style: const TextStyle(fontSize: 16)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildGpsRiddlePrompt() {
    // ... (Diese Methode bleibt unverändert)
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          icon: const Icon(Icons.explore_outlined),
          label: const Text('Navigation zum Zielort starten'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            textStyle: const TextStyle(fontSize: 16),
          ),
          onPressed: _startGpsNavigation,
        ),
      ],
    );
  }

  Widget _buildTextualRiddleWidget({required bool isMultipleChoice}) {
    // ... (Diese Methode bleibt unverändert)
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 16),
        isMultipleChoice
            ? _buildMultipleChoiceOptions()
            : _buildTextAnswerField(),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(_errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 16)),
          ),
        _buildHintSection(),
      ],
    );
  }

  Widget _buildMultipleChoiceOptions() {
    // ... (Diese Methode bleibt unverändert)
   return Column(
      children: (widget.clue.options ?? []).map((option) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          child: ElevatedButton(
            onPressed: () => _checkAnswer(userAnswer: option),
            child: Text(option, style: const TextStyle(fontSize: 16)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTextAnswerField() {
    // ... (Diese Methode bleibt unverändert)
   return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _answerController,
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'Antwort...'),
            onSubmitted: (_) => _checkAnswer(),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          style: IconButton.styleFrom(backgroundColor: Colors.amber),
          icon: const Icon(Icons.send, color: Colors.black),
          onPressed: () => _checkAnswer(),
        ),
      ],
    );
  }

  Widget _buildHintCard(int level, String hintText) {
    // ... (Diese Methode bleibt unverändert)
   return Card(
      margin: const EdgeInsets.only(top: 24),
      color: Colors.amber.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            const Icon(Icons.lightbulb_outline, color: Colors.amber),
            const SizedBox(width: 12),
            Expanded(child: MarkdownBody(data: "Hilfe $level: $hintText")),
          ],
        ),
      ),
    ); 
  }

  Widget _buildHintSection() {
    // ... (Diese Methode bleibt unverändert)
    return Column(
      children: [
        if (_hint1Triggered && widget.clue.hint1 != null)
          _buildHintCard(1, widget.clue.hint1!),
        
        if (_hint2Triggered && widget.clue.hint2 != null)
          _buildHintCard(2, widget.clue.hint2!),

        if (widget.clue.hint1 != null && !_hint1Triggered)
          _buildHintRequestButton(1),

        if (_isHint2ButtonVisible && !_hint2Triggered)
          _buildHintRequestButton(2),
      ],
    );
  }

  Widget _buildHintRequestButton(int hintLevel) {
    // ... (Diese Methode bleibt unverändert)
    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.lightbulb_outline),
        label: Text('Hinweis $hintLevel anfordern'),
        onPressed: () => _showHintConfirmationDialog(hintLevel),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.amber,
          side: BorderSide(color: Colors.amber.withOpacity(0.5)),
        ),
      ),
    );
  }
}