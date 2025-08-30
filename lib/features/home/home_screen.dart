// lib/features/home/home_screen.dart

import 'dart:async';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:clue_master/core/services/sound_service.dart';
import 'package:clue_master/features/shared/game_header.dart';
import 'package:clue_master/features/shared/qr_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pinput/pinput.dart';
import 'package:vibration/vibration.dart';
import 'package:provider/provider.dart'; // Added
import 'package:clue_master/core/theme/theme_provider.dart'; // Added

import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/repositories/hunt_repository.dart';
import '../clue/clue_detail_screen.dart';
import '../../main.dart';

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home_screen';

  final Hunt hunt;
  final HuntProgress huntProgress;
  final String? codeToAnimate;

  const HomeScreen({
    super.key,
    required this.hunt,
    required this.huntProgress,
    this.codeToAnimate,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();
  final _huntRepository = HuntRepository();
  final SoundService _soundService = SoundService();

  late Hunt _currentHunt;
  late Map<String, String> _normalizedMap;
  bool _showError = false;
  bool _isBusy = false;

  late HuntProgress _huntProgress;
  Timer? _stopwatchTimer;
  Duration _elapsedDuration = Duration.zero;

  StreamSubscription<Position>? _positionStreamSubscription;
  Position? _lastPosition;

  bool _isLocationTrackingActive = false;

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
    _huntProgress = widget.huntProgress;

    // Find the start clue and apply the mission briefing audio settings
    final startClue = _currentHunt.clues['STARTX'];
    if (startClue != null) {
      _currentHunt.clues['STARTX'] = startClue.copyWith(
        audioContentPath: _currentHunt.briefingAudioContentPath,
        audioLoop: _currentHunt.briefingAudioLoop,
        audioVolume: _currentHunt.briefingAudioVolume,
      );
    }

    _initializeClues();

    if (_huntProgress.startTime != null) {
      _startStopwatch();
      _startDistanceAndGeofenceTracking();
    }

    if (widget.codeToAnimate != null && widget.codeToAnimate!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startCodeAnimation(widget.codeToAnimate!);
      });
    } else if (_huntProgress.startTime == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Add any starting items the player doesn't already have.
        // This ensures that resuming a game after an admin adds new starting
        // items will grant the new items without duplicating existing ones.
        for (var itemId in widget.hunt.startingItemIds) {
          _huntProgress.collectedItemIds.add(itemId);
        }
        _processCode("STARTX");
      });
    } else {
      _codeFocusNode.requestFocus();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() {
    if (!_isBusy) {
      _refreshHuntData();
    }
    _startStopwatch();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _codeController.dispose();
    _codeFocusNode.dispose();
    _soundService.dispose();
    _stopwatchTimer?.cancel();
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  void _initializeClues() {
    _normalizedMap = {
      for (var code in _currentHunt.clues.keys) code.toLowerCase(): code,
    };
  }

  Future<void> _refreshHuntData() async {
    final allHunts = await _huntRepository.loadHunts();
    if (!mounted) return;
    final updatedHunt = allHunts.firstWhere((h) => h.name == widget.hunt.name,
        orElse: () => _currentHunt);
    setState(() {
      _currentHunt = updatedHunt;
      _initializeClues();
    });
  }

  void _startStopwatch() {
    if (_huntProgress.startTime == null || _stopwatchTimer?.isActive == true) return;

    _stopwatchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _elapsedDuration = _huntProgress.duration;
        });
      }
    });
  }

  void _stopStopwatch() {
    _stopwatchTimer?.cancel();
  }

  Future<void> _saveCurrentState() async {
    final allHunts = await _huntRepository.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == _currentHunt.name);
    if (index != -1) {
      allHunts[index] = _currentHunt;
      await _huntRepository.saveHunts(allHunts);
    }

    final allProgress = await _huntRepository.loadOngoingProgress();
    allProgress[_huntProgress.huntName] = _huntProgress;
    await _huntRepository.saveOngoingProgress(allProgress);
  }

  Future<void> _startDistanceAndGeofenceTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        setState(() => _isLocationTrackingActive = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bitte aktiviere die Standortdienste (GPS), um Geofences zu nutzen.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
            _showPermissionDialog('Die Standort-Berechtigung wurde verweigert. Geofences können nicht funktionieren.');
            setState(() => _isLocationTrackingActive = false);
        }
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        _showPermissionDialog('Die Standort-Berechtigung wurde dauerhaft verweigert. Bitte ändere dies in den App-Einstellungen, um Geofences zu nutzen.');
        setState(() => _isLocationTrackingActive = false);
      }
      return;
    } 

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStreamSubscription = Geolocator.getPositionStream(locationSettings: locationSettings).listen(
        (Position position) {
      if (!mounted) return;

      if (_lastPosition != null) {
        final distance = Geolocator.distanceBetween(
          _lastPosition!.latitude, _lastPosition!.longitude,
          position.latitude, position.longitude,
        );
        _huntProgress.distanceWalkedInMeters += distance;
      }
      _lastPosition = position;
      
      _checkGeofenceTriggers(position);
      _saveCurrentState();
    }, onError: (error) {
      if (mounted) setState(() => _isLocationTrackingActive = false);
    });

    if (mounted) {
      setState(() => _isLocationTrackingActive = true);
    }
  }

  void _showPermissionDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Berechtigung erforderlich'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('Abbrechen'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Einstellungen öffnen'),
            onPressed: () {
              Geolocator.openAppSettings();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _checkGeofenceTriggers(Position currentPosition) async {
    bool triggerFired = false;
    for (var trigger in _currentHunt.geofenceTriggers) {
      if (!trigger.hasBeenTriggered) {
        final distance = Geolocator.distanceBetween(
          currentPosition.latitude, currentPosition.longitude,
          trigger.latitude, trigger.longitude,
        );

        if (distance <= trigger.radius) {
          trigger.hasBeenTriggered = true;
          triggerFired = true;

          _soundService.playSound(SoundEffect.clueUnlocked);
          Vibration.vibrate(duration: 300);

          final triggerClue = Clue(
            code: trigger.id,
            type: 'text',
            content: trigger.message,
            description: 'Automatischer Hinweis (Geofence)',
            hasBeenViewed: true,
            solved: true,
            viewedTimestamp: DateTime.now(),
          );
          _currentHunt.clues[trigger.id] = triggerClue;

          String? rewardMessage;
          if (trigger.rewardItemId != null) {
            if (_huntProgress.collectedItemIds.add(trigger.rewardItemId!)) {
               final item = _currentHunt.items[trigger.rewardItemId!];
               final itemName = item?.name ?? 'unbekanntes Item';
               rewardMessage = 'Gegenstand erhalten: **$itemName**';
            }
          }

          // KORREKTUR: mounted-Check hinzugefügt
          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Nachricht entdeckt!'),
                content: SingleChildScrollView(
                  child: MarkdownBody(
                    data: trigger.message + (rewardMessage != null ? '\n\n$rewardMessage' : ''),
                  ),
                ),
                actions: [ TextButton( onPressed: () => Navigator.of(context).pop(), child: const Text('OK'),), ],
              ),
            );
          }
        }
      }
    }
    if (triggerFired) {
      await _saveCurrentState();
    }
  }

  void _startCodeAnimation(String code) {
    setState(() {
      _isBusy = true;
      _showError = false;
      _codeController.clear();
    });

    int charIndex = 0;
    Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (charIndex < code.length) {
        _soundService.playSound(SoundEffect.buttonClick);
        setState(() => _codeController.text += code[charIndex]);
        charIndex++;
      } else {
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) _processCode(code);
        });
      }
    });
  }

  void _submitManualCode() {
    if (_isBusy) return;
    Vibration.vibrate(duration: 50);
    _soundService.playSound(SoundEffect.buttonClick);
    _processCode(_codeController.text);
  }

  Future<void> _processCode(String code) async {
    if (!_isBusy) {
      setState(() => _isBusy = true);
    }

    final input = code.trim();
    if (input.isEmpty) {
      setState(() => _isBusy = false);
      return;
    }

    final norm = input.toLowerCase();

    if (_normalizedMap.containsKey(norm)) {
      if (_huntProgress.startTime == null) {
        setState(() {
          _huntProgress.startTime = DateTime.now();
          _startStopwatch();
          _startDistanceAndGeofenceTracking();
        });
      }

      if (!code.toUpperCase().contains('START')) {
        _soundService.playSound(SoundEffect.clueUnlocked);
      }
      final originalCode = _normalizedMap[norm]!;
      final clue = _currentHunt.clues[originalCode]!;

      _stopStopwatch();
      await _saveCurrentState();
      
      // KORREKTUR: mounted-Check hinzugefügt
      if (!mounted) return;
      
      final resultFromClue = await Navigator.push<dynamic>(
        context,
        MaterialPageRoute(
            builder: (_) => ClueDetailScreen(
                  hunt: _currentHunt,
                  clue: clue,
                  huntProgress: _huntProgress,
                  isLocationTrackingActive: _isLocationTrackingActive,
                )),
      );

      await _refreshHuntData();

      setState(() {
        _showError = false;
        _codeController.clear();
      });

      String? nextCodeToProcess;
      bool autoTriggerNext = clue.autoTriggerNextClue;

      if (resultFromClue is Map) {
        nextCodeToProcess = resultFromClue['code'];
        autoTriggerNext = resultFromClue['autoTrigger'] ?? true;
      } else if (resultFromClue is String) {
        nextCodeToProcess = resultFromClue;
      }
      
      nextCodeToProcess ??= clue.nextClueCode;
      
      if (nextCodeToProcess != null && nextCodeToProcess.isNotEmpty) {
        if (autoTriggerNext) {
          _startCodeAnimation(nextCodeToProcess);
        } else {
          // KORREKTUR: mounted-Check hinzugefügt
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Nächster Code freigeschaltet: $nextCodeToProcess')),
            );
          }
          _codeFocusNode.requestFocus();
          setState(() => _isBusy = false);
        }
      } else {
        _codeFocusNode.requestFocus();
        setState(() => _isBusy = false);
      }
    } else {
      _huntProgress.failedAttempts++;
      await _saveCurrentState();
      _soundService.playSound(SoundEffect.failure);
      Vibration.vibrate(pattern: [0, 200, 100, 200]);
      setState(() {
        _showError = true;
        _codeController.clear();
        _isBusy = false;
      });
      _codeFocusNode.requestFocus();
    }
  }

  Future<void> _scanAndSubmit() async {
    if (_isBusy) return;
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (code != null && code.isNotEmpty) {
      _processCode(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Zuerst das aktuelle Theme holen
    final theme = Provider.of<ThemeProvider>(context).theme;

    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: TextStyle(
          fontSize: 20,
          color: theme.onSurface, // THEME-FARBE FÜR TEXT
          fontWeight: FontWeight.w600,
          fontFamily: 'SpecialElite'),
      decoration: BoxDecoration(
        border: Border.all(color: theme.onSurface.withOpacity(0.3)), // THEME-FARBE FÜR RAND
        borderRadius: BorderRadius.circular(8),
        color: _isBusy ? theme.accent.withOpacity(0.1) : theme.surface, // THEME-FARBE FÜR HINTERGRUND
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: theme.accent), // THEME-FARBE FÜR FOKUS
    );

    final errorPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Colors.redAccent),
    );

    return Scaffold(
      appBar: GameHeader(
        hunt: _currentHunt,
        huntProgress: _huntProgress,
        elapsedTime: _elapsedDuration,
        isLocationTrackingActive: _isLocationTrackingActive,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const AutoSizeText(
                'Missions-Code eingeben:',
                style: TextStyle(fontSize: 24),
                maxLines: 1,
              ),
              const SizedBox(height: 24),
              Pinput(
                controller: _codeController,
                focusNode: _codeFocusNode,
                length: 6,
                keyboardType: TextInputType.text,
                inputFormatters: [
                  UpperCaseTextFormatter(),
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                ],
                enabled: !_isBusy,
                onCompleted: (pin) => _submitManualCode(),
                onChanged: (_) {
                  if (_showError) setState(() => _showError = false);
                },
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: focusedPinTheme,
                errorPinTheme: errorPinTheme,
                forceErrorState: _showError,
              ),
              SizedBox(
                height: 40,
                child: _showError
                    ? const Center(
                        child: Text(
                          'CODE UNGÜLTIG',
                          style: TextStyle(
                              color: Colors.redAccent, fontSize: 16),
                        ),
                      )
                    : null,
              ),
              const Text('oder'),
              const SizedBox(height: 8),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.amber[200],
                  minimumSize: const Size(120, 36), // Adjust width and height
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // Adjust padding
                ),
                onPressed: _isBusy ? null : _scanAndSubmit,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('QR-Code scannen'),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}