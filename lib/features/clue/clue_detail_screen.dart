import 'package:clue_master/features/clue/widgets/hint_section_widget.dart';
import 'package:just_audio/just_audio.dart';

import 'dart:async';
import 'dart:io';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vibration/vibration.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:clue_master/features/clue/gps_navigation_screen.dart';
import 'package:clue_master/features/clue/path_direction_screen.dart';
import 'package:clue_master/features/shared/game_header.dart';
import 'package:clue_master/features/clue/mission_evaluation_screen.dart';
import '../../core/services/sound_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/models/item.dart';
import '../../data/repositories/hunt_repository.dart';
import '../home/home_screen.dart';
import '../shared/media_widgets.dart';
import 'widgets/access_denied_widget.dart';
import 'widgets/riddle_display_widget.dart';
import 'package:clue_master/features/clue/magical_scanner_screen.dart';

class ClueDetailScreen extends StatefulWidget {
  final Hunt hunt;
  final Clue clue;
  final HuntProgress huntProgress;
  final bool isLocationTrackingActive;

  const ClueDetailScreen({
    super.key,
    required this.hunt,
    required this.clue,
    required this.huntProgress,
    required this.isLocationTrackingActive,
  });

  @override
  State<ClueDetailScreen> createState() => _ClueDetailScreenState();
}

class _ClueDetailScreenState extends State<ClueDetailScreen> {
  final _answerController = TextEditingController();
  final _huntRepository = HuntRepository();
  final _scrollController = ScrollController();
  final _soundService = SoundService();
  final _backgroundAudioPlayer = AudioPlayer();

  Map<String, Item> _allAvailableItems = {};
  bool _isSolved = false;
  String? _errorMessage;
  bool _contentVisible = false;

  bool _hint1Triggered = false;
  bool _hint2Triggered = false;
  bool _solutionTriggered = false;
  Timer? _hintTimer;
  bool _isHintAvailable = false;

  Timer? _stopwatchTimer;
  Duration _elapsedDuration = Duration.zero;
  bool _hasAccess = false;

  late String _currentContent;
  late String _currentContentType;
  String? _currentDescription;
  late Hunt _currentHunt;
  late List<ItemInteraction> _itemInteractions;

  StreamSubscription<Position>? _positionStream;
  XFile? _takenImage;
  ImageEffect? _imageEffectOverride;

  bool get _isInteractionPending =>
      _itemInteractions.any((i) => !i.hasBeenUsed);

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
    _soundService.soundsDisabled = widget.clue.disableAppSounds;
    _loadAllItems();
    _checkAccess();
    _playBackgroundAudio();

    if (_hasAccess) {
      widget.huntProgress.lastViewedClueCode = widget.clue.code;

      if (!widget.clue.hasBeenViewed) {
        if (widget.clue.notebookTrigger == NotebookTrigger.onEntry) {
          _addNotebookEntry(widget.clue);
        }
        _handleStationEntryEvents();
        widget.clue.hasBeenViewed = true;
        widget.clue.viewedTimestamp = DateTime.now();
        _saveHuntProgressInHuntFile(widget.clue);
      }
      
      _saveProgress();
    }

    _currentContent = widget.clue.content;
    _currentContentType = widget.clue.type;
    _currentDescription = widget.clue.description;
    _itemInteractions = widget.clue.itemInteractions
        .map((i) => ItemInteraction.fromJson(i.toJson()))
        .toList();
    _isSolved = widget.clue.solved && !widget.clue.isDecisionRiddle;

    if (widget.clue.riddleType == RiddleType.gpsTrigger && !_isSolved) {
      _startGpsMonitoring();
    }

    _startStopwatch();

    Timer(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _contentVisible = true);
    });

    if (widget.hunt.hintsEnabled && widget.clue.help.hasHints && !_isSolved) {
      _hintTimer = Timer(Duration(seconds: widget.hunt.hintDelayInSeconds), () {
        if (mounted) {
          setState(() {
            _isHintAvailable = true;
          });
          _soundService.playSound(SoundEffect.buttonClick);
        }
      });
    }
  }

  @override
  void dispose() {
    _answerController.dispose();
    _scrollController.dispose();
    _soundService.dispose();
    _backgroundAudioPlayer.dispose();
    _stopwatchTimer?.cancel();
    _hintTimer?.cancel();
    _positionStream?.cancel();
    super.dispose();
  }

  Future<void> _playBackgroundAudio() async {
    if (widget.clue.audioContentPath != null) {
      try {
        await _backgroundAudioPlayer.setAsset(widget.clue.audioContentPath!);
        await _backgroundAudioPlayer.setVolume(widget.clue.audioVolume);
        if (widget.clue.audioLoop) {
          await _backgroundAudioPlayer.setLoopMode(LoopMode.one);
        }
        _backgroundAudioPlayer.play();
      } catch (e) {
        debugPrint('Error playing background audio: $e');
      }
    }
  }

  Future<void> _startGpsMonitoring() async {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );
    _positionStream = Geolocator.getPositionStream(
            locationSettings: locationSettings)
        .listen((Position position) {
      if (widget.clue.latitude != null && widget.clue.longitude != null) {
        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          widget.clue.latitude!,
          widget.clue.longitude!,
        );
        if (distance <= (widget.clue.radius ?? 20.0)) {
          _solveRiddle();
          _positionStream?.cancel();
        }
      }
    });
  }

  Future<void> _handleStationEntryEvents() async {
    if (widget.clue.itemsToRemove.isNotEmpty) {
      List<String> removedItemNames = [];
      for (String itemId in widget.clue.itemsToRemove) {
        if (widget.huntProgress.collectedItemIds.remove(itemId)) {
          final item = _allAvailableItems[itemId];
          if (item != null) {
            removedItemNames.add(item.name);
          }
        }
      }
      if (removedItemNames.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Item${removedItemNames.length > 1 ? 's' : ''} entfernt: ${removedItemNames.join(', ')}'),
            backgroundColor: Colors.orange[800],
          ),
        );
      }
    }
    await _grantRewards(afterRiddleSolved: false);
  }

  Future<void> _loadAllItems() async {
    final huntItems = widget.hunt.items;
    final allItemsMap = Map<String, Item>.from(huntItems);
    for (var dItem in HuntRepository.defaultGlobalItems) {
      allItemsMap.putIfAbsent(dItem.id, () => dItem);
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
    if (widget.huntProgress.startTime == null ||
        _stopwatchTimer?.isActive == true) return;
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
    final allHunts = await _huntRepository.loadHunts();
    final huntIndex = allHunts.indexWhere((h) => h.name == widget.hunt.name);
    if (huntIndex != -1) {
      final clueKey = clueToSave.code;
      if (allHunts[huntIndex].clues.containsKey(clueKey)) {
        clueToSave.itemInteractions.clear();
        clueToSave.itemInteractions.addAll(_itemInteractions);
        allHunts[huntIndex].clues[clueKey] = clueToSave;
        await _huntRepository.saveHunts(allHunts);
      }
    }
  }

  Future<void> _saveProgress() async {
    final allProgress = await _huntRepository.loadOngoingProgress();
    allProgress[widget.huntProgress.huntName] = widget.huntProgress;
    await _huntRepository.saveOngoingProgress(allProgress);
  }

  Future<void> _useItem(String itemId) async {
    final interactionIndex =
        _itemInteractions.indexWhere((i) => i.itemId == itemId);

    if (interactionIndex == -1) {
      _soundService.playSound(SoundEffect.failure);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Das hat keine Wirkung.')),
        );
      }
      return;
    }

    final interaction = _itemInteractions[interactionIndex];

    if (interaction.hasBeenUsed) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Das hast du bereits erfolgreich benutzt.')),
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
        _currentDescription =
            interaction.successDescription ?? _currentDescription;
        interaction.hasBeenUsed = true;
        _isSolved = true;
        if (_currentContentType == 'image') {
          _imageEffectOverride = ImageEffect.none;
        }
      });

      await _saveHuntProgressInHuntFile(widget.clue);
    } else {
      _soundService.playSound(SoundEffect.failure);
      Vibration.vibrate(pattern: [0, 150, 80, 150]);

      final message = interaction.failureMessage ?? 'Das hat keine Wirkung.';

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(message), backgroundColor: Colors.orange[800]),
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
                  Icon(
                      item.itemCategory == ItemCategory.REGULAR
                          ? Icons.inventory_2_outlined
                          : Icons.construction,
                      size: 40,
                      color: Colors.white70),
                  const SizedBox(height: 8),
                  Text(item.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
            );
          },
        );
      },
    );
  }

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
      await _solveRiddle();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameHeader(
        hunt: widget.hunt,
        huntProgress: widget.huntProgress,
        elapsedTime: _elapsedDuration,
        onSkipRiddle:
            (widget.clue.isRiddle && !_isSolved && widget.hunt.allowRiddleSkips)
                ? _skipRiddle
                : null,
        isLocationTrackingActive: widget.isLocationTrackingActive,
        isHintAvailable: _isHintAvailable,
        onShowHint: _showHintSelectionDialog,
      ),
      body: _hasAccess
          ? _buildClueContent()
          : AccessDeniedWidget(
              requiredItem: _allAvailableItems[widget.clue.requiredItemId]),
    );
  }

  Widget _buildClueContent() {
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
                    if (widget.clue.type == 'gps_location' &&
                        widget.clue.stimulus != null)
                      _buildStimulusWidget(widget.clue.stimulus!)
                    else if (widget.clue.type == 'photo_task')
                      _buildPhotoTaskWidget()
                    else if (widget.clue.type == 'magical_scanner')
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MagicalScannerScreen(
                                clue: widget.clue,
                                onComplete: _solveRiddle,
                              ),
                            ),
                          );
                        },
                        child: const Text('Scanner starten'),
                      )
                    else
                      buildMediaWidgetForClue(
                        hunt: widget.hunt,
                        clue: Clue(
                          type: _currentContentType,
                          content: _currentContent,
                          description: _currentDescription,
                          imageEffect:
                              _imageEffectOverride ?? widget.clue.imageEffect,
                          textEffect: widget.clue.textEffect,
                          code: widget.clue.code,
                          autostartMedia: widget.clue.autostartMedia,
                          mediaOptions: widget.clue.mediaOptions,
                        ),
                      ),
                    const SizedBox(height: 16),
                    if (widget.clue.isRiddle) ...[
                      const Divider(
                          height: 24, thickness: 1, color: Colors.white24),
                      if (_isSolved)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24.0),
                          child: Text(
                            widget.clue.rewardText ?? 'Rätsel gelöst!',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(color: Colors.greenAccent),
                            textAlign: TextAlign.center,
                          ),
                        )
                      else
                        RiddleDisplayWidget(
                          clue: widget.clue,
                          answerController: _answerController,
                          errorMessage: _errorMessage,
                          onCheckAnswer: _checkAnswer,
                          onStartGpsNavigation: _startGpsNavigation,
                          onStartPathDirectionNavigation:
                              _startPathDirectionNavigation,
                          onMakeDecision: _makeDecision,
                          triggeredGeofenceIds:
                              widget.huntProgress.triggeredGeofenceIds,
                          allGeofenceTriggers: widget.hunt.geofenceTriggers,
                        )
                    ],
                    if (widget.clue.help.hasHints && widget.hunt.hintsEnabled)
                      HintSectionWidget(
                        clue: widget.clue,
                        hint1Triggered: _hint1Triggered,
                        hint2Triggered: _hint2Triggered,
                        solutionTriggered: _solutionTriggered,
                        onShowHint: _showHintConfirmationDialog,
                      ),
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

  Widget _buildStimulusWidget(Stimulus stimulus) {
    return Column(
      children: [
        Text(
          "Findet den folgenden Ort:",
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        buildMediaWidgetForClue(
          hunt: widget.hunt,
          clue: Clue(
            type: stimulus.type,
            content: stimulus.content,
            description: stimulus.description,
            code: 'stimulus',
            mediaOptions: const MediaOptions(),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoTaskWidget() {
    return Column(
      children: [
        if (widget.clue.taskDescription != null)
          Text(
            widget.clue.taskDescription!,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: 16),
        if (_takenImage != null)
          Image.file(File(_takenImage!.path))
        else
          const Icon(Icons.camera_alt, size: 120, color: Colors.grey),
      ],
    );
  }

  Widget _buildBottomButton() {
    if (widget.clue.type == 'photo_task') {
      if (_takenImage == null) {
        return ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50)),
          onPressed: _takePhoto,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Foto aufnehmen'),
        );
      } else {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                    child: OutlinedButton(
                        onPressed: _takePhoto, child: const Text('Neu'))),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _saveToGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Save'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _sharePhoto,
                    icon: const Icon(Icons.share),
                    label: const Text('Teilen'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              onPressed: () async {
                await _completeStation();
              },
              child: const Text('Nächste Station'),
            ),
          ],
        );
      }
    }

    if (_isSolved && widget.clue.isFinalClue) {
      return const SizedBox.shrink();
    }

    if (widget.clue.isFinalClue &&
        !widget.clue.isRiddle &&
        !_isInteractionPending &&
        !_isSolved) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50)),
        onPressed: () async {
          Vibration.vibrate(duration: 50);
          _soundService.playSound(SoundEffect.buttonClick);
          await _completeStation();
        },
        child: const Text('Mission beenden'),
      );
    }

    if (_isInteractionPending && !_isSolved) {
      return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50)),
        onPressed: _showItemSelectionDialog,
        icon: const Icon(Icons.backpack_outlined),
        label: const Text('Gegenstand benutzen'),
      );
    }

    if ((!widget.clue.isRiddle && !_isInteractionPending) || _isSolved) {
      if (widget.clue.isDecisionRiddle) {
        return const SizedBox.shrink();
      }
      final bool hasNextCode =
          _isSolved && (widget.clue.nextClueCode?.isNotEmpty ?? false);
      final String buttonText =
          hasNextCode ? 'Zur nächsten Station' : 'Nächsten Code eingeben';
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50)),
        onPressed: () async {
          Vibration.vibrate(duration: 50);
          _soundService.playSound(SoundEffect.buttonClick);
          await _completeStation();
        },
        child: Text(buttonText),
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _completeStation() async {
    if (widget.clue.notebookTrigger == NotebookTrigger.onSolve) {
      await _addNotebookEntry(widget.clue);
    }

    if (widget.clue.isFinalClue) {
      _solveRiddle();
    } else {
      final nextClueCode = widget.clue.nextClueCode;
      if (nextClueCode != null && nextClueCode.isNotEmpty) {
        final nextClue = _currentHunt.clues[nextClueCode];
        if (nextClue != null) {
          if (widget.clue.transitionType == TransitionType.directJump || widget.clue.transitionType == TransitionType.geoDirectJump) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => ClueDetailScreen(
                  hunt: _currentHunt,
                  clue: nextClue,
                  huntProgress: widget.huntProgress,
                  isLocationTrackingActive: widget.isLocationTrackingActive,
                ),
              ),
            );
          } else {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: HomeScreen.routeName),
                builder: (_) => HomeScreen(
                  hunt: _currentHunt,
                  huntProgress: widget.huntProgress,
                  codeToAnimate:
                      (widget.clue.transitionType == TransitionType.animatedInput || widget.clue.transitionType == TransitionType.geoAnimatedInput)
                          ? nextClueCode
                          : null,
                ),
              ),
              (route) => route.isFirst,
            );
          }
        }
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            settings: const RouteSettings(name: HomeScreen.routeName),
            builder: (_) => HomeScreen(
              hunt: _currentHunt,
              huntProgress: widget.huntProgress,
            ),
          ),
          (route) => route.isFirst,
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _takenImage = image;
      });
    }
  }

  Future<void> _sharePhoto() async {
    if (_takenImage == null) return;
    try {
      final text = widget.clue.shareOptions?.shareText;
      await Share.shareXFiles(
        [_takenImage!],
        text: (text != null && text.trim().isNotEmpty) ? text : null,
      );
      _solveRiddle();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Konnte Foto nicht teilen: $e')),
        );
      }
    }
  }

  Future<void> _saveToGallery() async {
    if (_takenImage == null) return;
    try {
      if (Platform.isAndroid) {
        final photos = await Permission.photos.request();
        if (!photos.isGranted) {
          final storage = await Permission.storage.request();
          if (!storage.isGranted) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Keine Berechtigung zum Speichern.')),
              );
            }
            return;
          }
        }
      }

      final res = await SaverGallery.saveFile(
        file: _takenImage!.path,
        name: 'clue_${DateTime.now().millisecondsSinceEpoch}.jpg',
        androidRelativePath: 'Pictures/MissionControl',
        androidExistNotSave: false,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(res.isSuccess
                  ? 'In Galerie gespeichert.'
                  : 'Konnte nicht speichern.')),
        );
        if (res.isSuccess) {
          _solveRiddle();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fehler beim Speichern: $e')),
        );
      }
    }
  }

  void _checkAnswer({String? userAnswer, bool? isPatternCorrect}) async {
    bool isCorrect = false;
    if (isPatternCorrect != null) {
      isCorrect = isPatternCorrect;
    } else {
      final correctAnswer = widget.clue.answer?.trim().toLowerCase();
      final providedAnswer =
          (userAnswer ?? _answerController.text).trim().toLowerCase();
      isCorrect = (correctAnswer == providedAnswer);
    }

    if (isCorrect) {
      await _solveRiddle();
    } else {
      Vibration.vibrate(pattern: [0, 200, 100, 200]);
      _soundService.playSound(SoundEffect.failure);
      setState(() {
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
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
          builder: (_) => PathDirectionScreen(clue: widget.clue)),
    );
    if (result == true) await _solveRiddle();
  }

  void _startGpsNavigation() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => GpsNavigationScreen(clue: widget.clue)),
    );
    if (result == true) await _solveRiddle();
  }

  Future<void> _addNotebookEntry(Clue clue) async {
    if (clue.notebookEntry != null && clue.notebookEntry!.isNotEmpty) {
      final newLogEntry = {
        'station': clue.name ?? 'Station: ${clue.code}',
        'entry': clue.notebookEntry!,
      };

      final alreadyExists = widget.huntProgress.automaticLogEntries.any(
          (entry) =>
              entry['station'] == newLogEntry['station'] &&
              entry['entry'] == newLogEntry['entry']);

      if (!alreadyExists) {
        widget.huntProgress.automaticLogEntries.add(newLogEntry);
        await _saveProgress(); 
        if (mounted) {
          final controller = ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.edit_note, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Neuer Eintrag im Logbuch!'),
                ],
              ),
              duration: Duration(seconds: 2),
            ),
          );
          await controller.closed;
        }
      }
    }
  }

  Future<void> _solveRiddle() async {
    if (!mounted || _isSolved) return;

    Vibration.vibrate(duration: 100);
    _soundService.playSound(SoundEffect.success);

    if (widget.clue.notebookTrigger == NotebookTrigger.onSolve) {
      await _addNotebookEntry(widget.clue);
    }

    await _grantRewards(afterRiddleSolved: true);

    widget.clue.solved = true;
    await _saveHuntProgressInHuntFile(widget.clue);
    await _saveProgress(); 

    if (mounted) {
      setState(() => _isSolved = true);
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

    debugPrint(
        'ClueDetailScreen: _solveRiddle - isFinalClue: ${widget.clue.isFinalClue}');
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
                    hunt: widget.hunt, progress: widget.huntProgress),
              ),
            );
          }
        });
      }
    }
  }

  Future<void> _makeDecision(int choiceIndex) async {
    if (!mounted) return;

    Vibration.vibrate(duration: 50);
    _soundService.playSound(SoundEffect.buttonClick);

    if (widget.clue.notebookTrigger == NotebookTrigger.onSolve) {
      await _addNotebookEntry(widget.clue);
    }

    await _grantRewards(afterRiddleSolved: true);

    String? nextCode;
    if (widget.clue.decisionNextClueCodes != null &&
        widget.clue.decisionNextClueCodes!.length > choiceIndex) {
      nextCode = widget.clue.decisionNextClueCodes![choiceIndex];
    }

    TransitionType transition = TransitionType.animatedInput;
    if (widget.clue.decisionTransitions.length > choiceIndex) {
      transition = widget.clue.decisionTransitions[choiceIndex];
    }

    if (mounted) {
      Clue? nextClue;
      if (nextCode != null) {
        nextClue = _currentHunt.clues[nextCode];
      }

      if ((transition == TransitionType.directJump || transition == TransitionType.geoDirectJump) && nextClue != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ClueDetailScreen(
              hunt: _currentHunt,
              clue: nextClue!,
              huntProgress: widget.huntProgress,
              isLocationTrackingActive: widget.isLocationTrackingActive,
            ),
          ),
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            settings: const RouteSettings(name: HomeScreen.routeName),
            builder: (_) => HomeScreen(
              hunt: _currentHunt,
              huntProgress: widget.huntProgress,
              codeToAnimate:
                  ((transition == TransitionType.animatedInput || transition == TransitionType.geoAnimatedInput) && nextCode != null)
                      ? nextCode
                      : null,
            ),
          ),
          (route) => route.isFirst,
        );
      }
    }
  }

  Future<void> _grantRewards({bool afterRiddleSolved = false}) async {
    if (widget.clue.rewards.isEmpty) return;

    List<Item> newItems = [];
    for (final reward in widget.clue.rewards) {
      if ((afterRiddleSolved && reward.rewardType == RewardType.all) ||
          (!afterRiddleSolved && reward.rewardType == RewardType.auto)) {
        if (widget.huntProgress.collectedItemIds.add(reward.itemId)) {
          final item = _allAvailableItems[reward.itemId];
          if (item != null) {
            newItems.add(item);
          }
        }
      }
    }

    if (newItems.isNotEmpty && mounted) {
      _soundService.playSound(SoundEffect.clueUnlocked);
      for (final item in newItems) {
        await _showItemRewardDialog(item);
      }
    }
  }

  Future<void> _showItemRewardDialog(Item item) async {
    final confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
    confettiController.play();

    Widget buildItemThumbnail(Item item, Color accentColor) {
      if (item.thumbnailPath.startsWith('ICON:')) {
        final iconName = item.thumbnailPath.replaceFirst('ICON:', '');
        IconData iconData;
        switch (iconName) {
          case 'highlight':
            iconData = Icons.highlight;
            break;
          case 'password':
            iconData = Icons.password;
            break;
          default:
            iconData = Icons.construction;
        }
        return Icon(iconData, size: 80, color: accentColor);
      } else if (item.thumbnailPath.isNotEmpty) {
        if (item.thumbnailPath.startsWith('file://')) {
          return Image.file(
              File(item.thumbnailPath.replaceFirst('file://', '')),
              height: 80,
              fit: BoxFit.contain);
        } else {
          return Image.asset(item.thumbnailPath,
              height: 80, fit: BoxFit.contain);
        }
      }
      return Icon(Icons.category_outlined, size: 80, color: Colors.white38);
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Stack(
          alignment: Alignment.center,
          children: [
            AlertDialog(
              title: const Text('Gegenstand erhalten!'),
              content: SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    buildItemThumbnail(item, Colors.amber),
                    const SizedBox(height: 20),
                    Text(item.name,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: Colors.amber)),
                    if (item.description != null &&
                        item.description!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(item.description!, textAlign: TextAlign.center),
                    ]
                  ],
                ),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: <Widget>[
                ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('Super!'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showHintSelectionDialog() async {
    await showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Funkgerät',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                const Text('Welche Hilfe möchtest du anfordern?'),
                const Divider(height: 24),
                if (widget.clue.help.hint1 != null && !_hint1Triggered)
                  ListTile(
                    leading: const Icon(Icons.lightbulb_outline,
                        color: Colors.amber),
                    title: const Text('Hinweis 1 anfordern'),
                    onTap: () {
                      Navigator.pop(context);
                      _showHintConfirmationDialog(1);
                    },
                  ),
                if (widget.clue.help.hint2 != null &&
                    _hint1Triggered &&
                    !_hint2Triggered)
                  ListTile(
                    leading: const Icon(Icons.lightbulb, color: Colors.orange),
                    title: const Text('Hinweis 2 anfordern'),
                    onTap: () {
                      Navigator.pop(context);
                      _showHintConfirmationDialog(2);
                    },
                  ),
                if (widget.clue.help.solution != null &&
                    (_hint1Triggered || _hint2Triggered) &&
                    !_solutionTriggered)
                  ListTile(
                    leading: const Icon(Icons.vpn_key_outlined,
                        color: Colors.redAccent),
                    title: const Text('Lösung anzeigen'),
                    onTap: () {
                      Navigator.pop(context);
                      _showHintConfirmationDialog(3);
                    },
                  ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.cancel_outlined),
                  title: const Text('Abbrechen'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showHintConfirmationDialog(int hintLevel) async {
    final String title =
        hintLevel == 3 ? 'Lösung anzeigen?' : 'Hinweis anfordern?';
    final String content = hintLevel == 3
        ? 'Bist du sicher? Die Station wird dadurch sofort als gelöst markiert. Dies führt zu erheblichem Punktabzug.'
        : widget.hunt.hintDeductsPoints
            ? 'Bist du sicher? Das Anfordern von Hinweisen führt zu Punktabzug in der Endauswertung.'
            : 'Möchtest du einen Tipp erhalten?';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Abbrechen')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
                hintLevel == 3 ? 'Ja, Lösung anzeigen' : 'Ja, Hinweis anzeigen'),
            style: TextButton.styleFrom(
                foregroundColor:
                    hintLevel == 3 ? Colors.redAccent : Colors.orangeAccent),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        if (hintLevel == 1) {
          widget.huntProgress.hintsUsed++;
          _hint1Triggered = true;
        } else if (hintLevel == 2) {
          widget.huntProgress.hintsUsed++;
          _hint2Triggered = true;
        } else if (hintLevel == 3) {
          widget.huntProgress.skippedRiddlesCount++;
          _solutionTriggered = true;
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted && !_isSolved) {
              _solveRiddle();
            }
          });
        }
      });
    }
  }
}

