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
  final Clue? directJumpClue;

  const HomeScreen({
    super.key,
    required this.hunt,
    required this.huntProgress,
    this.codeToAnimate,
    this.directJumpClue,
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

    _initializeClues();

    if (_huntProgress.startTime != null) {
      _startStopwatch();
      _startDistanceAndGeofenceTracking();
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.directJumpClue != null) {
        _navigateToClueDetail(widget.directJumpClue!);
      } else if (widget.codeToAnimate != null && widget.codeToAnimate!.isNotEmpty) {
        _startCodeAnimation(widget.codeToAnimate!);
      } else if (_huntProgress.startTime == null) {
        for (var itemId in widget.hunt.startingItemIds) {
          _huntProgress.collectedItemIds.add(itemId);
        }
        _processCode("STARTX");
      } else {
        _codeFocusNode.requestFocus();
      }
    });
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
    // KORREKTUR: Lädt den Spielstand neu, wenn man zu diesem Bildschirm zurückkehrt.
    // Das stellt sicher, dass der "Zurück"-Button korrekt angezeigt wird.
    _refreshData();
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

  // KORREKTUR: Kombinierte Methode zum Neuladen von Hunt und Progress.
  Future<void> _refreshData() async {
    final loadedHunts = await _huntRepository.loadHunts();
    final loadedProgress = await _huntRepository.loadOngoingProgress();
    if (mounted) {
      setState(() {
        _currentHunt = loadedHunts.firstWhere((h) => h.name == widget.hunt.name, orElse: () => _currentHunt);
        _huntProgress = loadedProgress[widget.hunt.name] ?? _huntProgress;
        _initializeClues();
      });
    }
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
          
          if (trigger.notebookEntry != null && trigger.notebookEntry!.isNotEmpty) {
            final newLogEntry = {
              'station': 'Ort: ${trigger.id}',
              'entry': trigger.notebookEntry!,
            };
            if (!_huntProgress.automaticLogEntries.any((e) => e['station'] == newLogEntry['station'] && e['entry'] == newLogEntry['entry'])) {
              _huntProgress.automaticLogEntries.add(newLogEntry);
               if(mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(
                     content: Row(
                       children: [
                         Icon(Icons.edit_note, color: Colors.white),
                         SizedBox(width: 8),
                         Text('Neuer Eintrag im Logbuch!'),
                       ],
                     ),
                     duration: Duration(seconds: 3),
                   ),
                 );
               }
            }
          }

          String? rewardMessage;
          if (trigger.rewardItemId != null) {
            if (_huntProgress.collectedItemIds.add(trigger.rewardItemId!)) {
               final item = _currentHunt.items[trigger.rewardItemId!];
               final itemName = item?.name ?? 'unbekanntes Item';
               rewardMessage = 'Gegenstand erhalten: **$itemName**';
            }
          }

          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Nachricht entdeckt!'),
                content: SingleChildScrollView(
                  child: MarkdownBody(
                    data: '${trigger.message}${rewardMessage != null ? '\n\n$rewardMessage' : ''}',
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
      
      if (!mounted) return;
      
      await _navigateToClueDetail(clue);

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

  Future<void> _navigateToClueDetail(Clue clue) async {
     await Navigator.push<dynamic>(
        context,
        MaterialPageRoute(
            builder: (_) => ClueDetailScreen(
                  hunt: _currentHunt,
                  clue: clue,
                  huntProgress: _huntProgress,
                  isLocationTrackingActive: _isLocationTrackingActive,
                )),
      );

    await _refreshData();
    if (!mounted) return;

    final latestClueState = _currentHunt.clues[clue.code]!;

    setState(() {
      _showError = false;
      _codeController.clear();
    });

    final nextCodeToProcess = latestClueState.nextClueCode;

    if (nextCodeToProcess != null && nextCodeToProcess.isNotEmpty && !latestClueState.isFinalClue) {
      switch (latestClueState.transitionType) {
        case TransitionType.animatedInput:
        case TransitionType.geoAnimatedInput:
          _startCodeAnimation(nextCodeToProcess);
          break;
        case TransitionType.directJump:
        case TransitionType.geoDirectJump:
          final nextClue = _currentHunt.clues[nextCodeToProcess];
          if (nextClue != null) {
            // Guard against async gaps
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  settings: const RouteSettings(name: HomeScreen.routeName),
                  builder: (_) => HomeScreen(
                    hunt: _currentHunt,
                    huntProgress: _huntProgress,
                    directJumpClue: nextClue,
                  ),
                ),
              );
            }
          } else {
            _codeFocusNode.requestFocus();
            setState(() => _isBusy = false);
          }
          break;
        case TransitionType.manual:
          _codeFocusNode.requestFocus();
          setState(() => _isBusy = false);
          break;
      }
    } else {
      _codeFocusNode.requestFocus();
      setState(() => _isBusy = false);
    }
  }

  // NEU: Navigiert zur zuletzt angesehenen Station.
  Future<void> _navigateToLastClue() async {
    if (_isBusy || _huntProgress.lastViewedClueCode == null) return;
    _soundService.playSound(SoundEffect.buttonClick);
    final lastCode = _huntProgress.lastViewedClueCode!;
    final clue = _currentHunt.clues[lastCode];
    if (clue != null) {
      _stopStopwatch();
      await _saveCurrentState();
      if (!mounted) return;
      await _navigateToClueDetail(clue);
    } else {
      // Fallback, falls die Station nicht mehr existiert
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konnte letzte Station nicht finden.')),
      );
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
    final theme = Theme.of(context).colorScheme;

    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: TextStyle(
          fontSize: 20,
          color: theme.onSurface,
          fontWeight: FontWeight.w600,
          fontFamily: 'SpecialElite'),
      decoration: BoxDecoration(
        border: Border.all(color: theme.onSurface.withAlpha(70)),
        borderRadius: BorderRadius.circular(8),
        color: _isBusy ? theme.secondary.withAlpha(25) : theme.surface,
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: theme.secondary),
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
              // NEU: "Zurück zur letzten Station"-Button
              if (_huntProgress.lastViewedClueCode != null) ...[
                OutlinedButton.icon(
                  onPressed: _navigateToLastClue,
                  icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                  label: const Text('Zurück zur letzten Station'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white38),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('oder'),
                const SizedBox(height: 8),
              ] else ... [
                const Text('oder'),
                const SizedBox(height: 8),
              ],
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.amber[200],
                  minimumSize: const Size(120, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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

