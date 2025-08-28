// lib/features/shared/media_widgets.dart

import 'package:clue_master/features/shared/widgets/fragmentation_widget.dart';
import 'package:clue_master/features/shared/widgets/mosaic_widget.dart';
import 'package:clue_master/features/shared/widgets/reveal_mask_widget.dart';
import 'package:clue_master/features/shared/widgets/time_trigger_widget.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:clue_master/data/models/clue.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';

// NEU: Ein interaktives Widget für Bilder mit schaltbaren Effekten
class InteractiveImageWrapper extends StatefulWidget {
  final Clue clue;
  const InteractiveImageWrapper({super.key, required this.clue});

  @override
  State<InteractiveImageWrapper> createState() => _InteractiveImageWrapperState();
}

class _InteractiveImageWrapperState extends State<InteractiveImageWrapper> {
  late ImageEffect _currentEffect;

  @override
  void initState() {
    super.initState();
    _currentEffect = widget.clue.imageEffect;
  }

  @override
  Widget build(BuildContext context) {
    // Wenn der Puzzle-Effekt aktiv ist, zeige nur das Puzzle-Widget an.
    if (_currentEffect == ImageEffect.puzzle) {
      return ImagePuzzleWidget(imagePath: widget.clue.content);
    } else if (_currentEffect == ImageEffect.revealMask) {
      return RevealMaskWidget(imagePath: widget.clue.content);
    } else if (_currentEffect == ImageEffect.fragmentation) {
      return FragmentationWidget(imagePath: widget.clue.content);
    } else if (_currentEffect == ImageEffect.timeTrigger) {
      return TimeTriggerWidget(imagePath: widget.clue.content);
    } else if (_currentEffect == ImageEffect.mosaic) {
      return MosaicWidget(imagePath: widget.clue.content);
    }

    Widget image = widget.clue.content.startsWith('file://')
        ? Image.file(File(widget.clue.content.replaceFirst('file://', '')))
        : Image.asset(widget.clue.content);

    // Wende den ausgewählten Filter an
    if (_currentEffect == ImageEffect.blackAndWhite) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0,      0,      0,      1, 0,
        ]),
        child: image,
      );
    } else if (_currentEffect == ImageEffect.invertColors) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          -1, 0,  0,  0, 255,
           0,-1,  0,  0, 255,
           0, 0, -1,  0, 255,
           0, 0,  0,  1, 0,
        ]),
        child: image,
      );
    } else if (_currentEffect == ImageEffect.blur) {
      image = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
        child: image,
      );
    } else if (_currentEffect == ImageEffect.blurStrong) {
      image = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
        child: image,
      );
    } else if (_currentEffect == ImageEffect.posterize) {
      // This is a placeholder for the posterize effect.
      // The actual implementation requires more complex image manipulation.
      image = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.393, 0.769, 0.189, 0, 0,
          0.349, 0.686, 0.168, 0, 0,
          0.272, 0.534, 0.131, 0, 0,
          0,     0,     0,     1, 0,
        ]),
        child: image,
      );
    } else if (_currentEffect == ImageEffect.parchment) {
      image = Stack(
        children: [
          image,
          Image.asset('assets/images/parchment_overlay.png', fit: BoxFit.cover),
        ],
      );
    }

    return image;
  }
}


Widget buildMediaWidgetForClue({required Clue clue}) {
  Widget mediaWidget;
  switch (clue.type) {
    case 'text':
      mediaWidget = Column(
        children: [
          Text(
            clue.content,
            style: const TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
          if (clue.description != null && clue.description!.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Divider(thickness: 1, color: Colors.white24),
            const SizedBox(height: 24),
            MorseCodeWidget(text: clue.description!, effect: clue.textEffect),
          ]
        ],
      );
      return mediaWidget;

    case 'image':
      // Das neue interaktive Widget wird hier verwendet
      mediaWidget = InteractiveImageWrapper(clue: clue);
      break;
    case 'audio':
      mediaWidget = AudioPlayerWidget(
        path: clue.content,
        autostart: clue.autostartMedia,
        mediaOptions: clue.mediaOptions,
      );
      break;
    case 'video':
      mediaWidget = VideoPlayerWidget(
        path: clue.content,
        autostart: clue.autostartMedia,
        mediaOptions: clue.mediaOptions,
      );
      break;
    default:
      mediaWidget = const Center(child: Text('Unbekannter Inhaltstyp'));
  }

  // Diese äußere Spalte wird jetzt nur noch für Bild, Audio und Video verwendet,
  // um deren optionale (kursiv formatierte) Beschreibung anzuzeigen.
  return Column(
    children: [
      mediaWidget,
      if (clue.description != null && clue.description!.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(clue.description!,
            style:
                const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            textAlign: TextAlign.center),
      ],
    ],
  );
}

// ============================================================
// STARK ÜBERARBEITET: MorseCodeWidget ist jetzt interaktiv
// ============================================================
class MorseCodeWidget extends StatefulWidget {
  final String text;
  final TextEffect effect;

  const MorseCodeWidget({
    super.key,
    required this.text,
    this.effect = TextEffect.none,
  });

  @override
  State<MorseCodeWidget> createState() => _MorseCodeWidgetState();
}

class _MorseCodeWidgetState extends State<MorseCodeWidget> {
  final AudioPlayer _dotPlayer = AudioPlayer();
  final AudioPlayer _dashPlayer = AudioPlayer();
  bool _isPlaying = false;

  static const Map<String, String> _morseCodeMap = {
    'A': '.-', 'B': '-...', 'C': '-.-.', 'D': '-..', 'E': '.', 'F': '..-.',
    'G': '--.', 'H': '....', 'I': '..', 'J': '.---', 'K': '-.-', 'L': '.-..',
    'M': '--', 'N': '-.', 'O': '---', 'P': '.--.', 'Q': '--.-', 'R': '.-.',
    'S': '...', 'T': '-', 'U': '..-', 'V': '...-', 'W': '.--', 'X': '-..-',
    'Y': '-.--', 'Z': '--..', '1': '.----', '2': '..---', '3': '...--',
    '4': '....-', '5': '.....', '6': '-....', '7': '--...', '8': '---..',
    '9': '----.', '0': '-----', ' ': '/'
  };

  @override
  void initState() {
    super.initState();
    _dotPlayer.setAsset('assets/audio/dot.mp3');
    _dashPlayer.setAsset('assets/audio/dash.mp3');
  }

  @override
  void dispose() {
    _dotPlayer.dispose();
    _dashPlayer.dispose();
    super.dispose();
  }

  String _applyEffect(String content, TextEffect effect) {
    switch (effect) {
      case TextEffect.morseCode:
        return _toMorseCode(content);
      case TextEffect.reverse:
        return content.split('').reversed.join('');
      case TextEffect.noVowels:
        return content.replaceAll(RegExp(r'[aeiouAEIOU]'), '');
      case TextEffect.mirrorWords:
        return content.split(' ').map((word) => word.split('').reversed.join('')).join(' ');
      case TextEffect.none:
        return content;
    }
  }

  String _toMorseCode(String input) {
    return input
        .toUpperCase()
        .split('')
        .map((char) => _morseCodeMap[char] ?? '')
        .join(' ');
  }

  Future<void> _playMorseSequence() async {
    if (_isPlaying) return;
    setState(() => _isPlaying = true);

    final morseString = _toMorseCode(widget.text);

    for (final char in morseString.split('')) {
      if (!mounted) break;
      switch (char) {
        case '.':
          await _dotPlayer.seek(Duration.zero);
          await _dotPlayer.play();
          await Future.delayed(const Duration(milliseconds: 200));
          break;
        case '-':
          await _dashPlayer.seek(Duration.zero);
          await _dashPlayer.play();
          await Future.delayed(const Duration(milliseconds: 400));
          break;
        case ' ':
          await Future.delayed(const Duration(milliseconds: 200));
          break;
        case '/':
          await Future.delayed(const Duration(milliseconds: 400));
          break;
      }
    }
    if (mounted) {
      setState(() => _isPlaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayText = _applyEffect(widget.text, widget.effect);
    final isMorse = widget.effect == TextEffect.morseCode;

    return Column(
      children: [
        Text(
          displayText,
          style: TextStyle(
            fontSize: isMorse ? 24 : 18,
            fontFamily: isMorse ? 'SpecialElite' : null,
          ),
          textAlign: TextAlign.center,
        ),
        if (isMorse) ...[
          const SizedBox(height: 16),
          IconButton(
            icon: Icon(_isPlaying ? Icons.stop_circle_outlined : Icons.play_circle_outline, size: 40),
            color: Colors.amber,
            onPressed: _isPlaying ? null : _playMorseSequence,
          ),
        ]
      ],
    );
  }
}


// ... (Rest der Datei: ImagePuzzleWidget, AudioPlayerWidget, VideoPlayerWidget bleiben unverändert)
class ImagePuzzleWidget extends StatefulWidget {
  final String imagePath;
  const ImagePuzzleWidget({super.key, required this.imagePath});

  @override
  State<ImagePuzzleWidget> createState() => _ImagePuzzleWidgetState();
}

class _ImagePuzzleWidgetState extends State<ImagePuzzleWidget> {
  List<Uint8List>? _puzzlePieces;
  int? _selectedPieceIndex;

  @override
  void initState() {
    super.initState();
    _createPuzzle();
  }

  Future<void> _createPuzzle() async {
    Uint8List imageBytes;
    if (widget.imagePath.startsWith('file://')) {
      imageBytes =
          await File(widget.imagePath.replaceFirst('file://', '')).readAsBytes();
    } else {
      final byteData = await rootBundle.load(widget.imagePath);
      imageBytes = byteData.buffer.asUint8List();
    }

    final originalImage = img.decodeImage(imageBytes);
    if (originalImage == null) return;

    final pieceWidth = originalImage.width ~/ 3;
    final pieceHeight = originalImage.height ~/ 3;
    final pieces = <Uint8List>[];
    for (int y = 0; y < 3; y++) {
      for (int x = 0; x < 3; x++) {
        final piece = img.copyCrop(originalImage,
            x: x * pieceWidth, y: y * pieceHeight, width: pieceWidth, height: pieceHeight);
        pieces.add(Uint8List.fromList(img.encodePng(piece)));
      }
    }

    pieces.shuffle(Random());

    setState(() {
      _puzzlePieces = pieces;
    });
  }

  void _onPieceTap(int index) {
    setState(() {
      if (_selectedPieceIndex == null) {
        _selectedPieceIndex = index;
      } else {
        final temp = _puzzlePieces![_selectedPieceIndex!];
        _puzzlePieces![_selectedPieceIndex!] = _puzzlePieces![index];
        _puzzlePieces![index] = temp;
        _selectedPieceIndex = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_puzzlePieces == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.0,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: 9,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _onPieceTap(index),
                child: Container(
                  decoration: BoxDecoration(
                    border: _selectedPieceIndex == index
                        ? Border.all(color: Colors.amber, width: 4)
                        : null,
                  ),
                  child: Image.memory(_puzzlePieces![index], fit: BoxFit.cover),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Tippe zwei Teile an, um sie zu tauschen.',
          style: TextStyle(fontStyle: FontStyle.italic),
        ),
      ],
    );
  }
}

// Ersetze das bestehende AudioPlayerWidget durch dieses hier:

class AudioPlayerWidget extends StatefulWidget {
  final String path;
  final bool autostart;
  final MediaOptions mediaOptions;
  const AudioPlayerWidget({super.key, required this.path, this.autostart = false, required this.mediaOptions});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      if (widget.path.startsWith('file://')) {
        final filePath = widget.path.replaceFirst('file://', '');
        await _player.setFilePath(filePath);
      } else {
        await _player.setAsset(widget.path);
      }
      if (widget.mediaOptions.loop) {
        _player.setLoopMode(LoopMode.one);
      }
      if (widget.autostart) {
        _player.play();
      }
    } catch (e) {
      debugPrint("Fehler beim Laden der Audio-Datei: $e");
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.audiotrack, size: 120, color: Colors.amber),
        const SizedBox(height: 24),
        if (!widget.mediaOptions.hideControls)
          StreamBuilder<PlayerState>(
            stream: _player.playerStateStream,
            builder: (context, snapshot) {
              final playerState = snapshot.data;
              final processingState = playerState?.processingState;
              final playing = playerState?.playing;

              Widget playPauseButton;
              if (processingState == ProcessingState.loading ||
                  processingState == ProcessingState.buffering) {
                playPauseButton = const CircularProgressIndicator();
              } else if (playing != true) {
                playPauseButton = IconButton(
                  icon: const Icon(Icons.play_circle_fill, size: 80),
                  color: Colors.amber,
                  onPressed: _player.play,
                );
              } else if (processingState != ProcessingState.completed) {
                playPauseButton = IconButton(
                  icon: const Icon(Icons.pause_circle_filled, size: 80),
                  color: Colors.amber,
                  onPressed: _player.pause,
                );
              } else {
                playPauseButton = IconButton(
                  icon: const Icon(Icons.replay_circle_filled, size: 80),
                  color: Colors.amber,
                  onPressed: () => _player.seek(Duration.zero),
                );
              }

              return Column(
                children: [
                  playPauseButton,
                  StreamBuilder<Duration?>(
                    stream: _player.positionStream,
                    builder: (context, positionSnapshot) {
                      final position = positionSnapshot.data ?? Duration.zero;
                      final duration = _player.duration ?? Duration.zero;

                      return Column(
                        children: [
                          Slider(
                            min: 0.0,
                            max: duration.inSeconds.toDouble(),
                            // KORREKTUR: Hier wird die clamp()-Methode angewendet
                            value: position.inSeconds.toDouble().clamp(0.0, duration.inSeconds.toDouble()),
                            onChanged: (newValue) {
                              _player.seek(Duration(seconds: newValue.toInt()));
                            },
                            activeColor: Colors.amber,
                            inactiveColor: Colors.amber.withOpacity(0.3),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${position.inMinutes.remainder(60).toString().padLeft(2, '0')}:${position.inSeconds.remainder(60).toString().padLeft(2, '0')}',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                Text(
                                  '${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}:${duration.inSeconds.remainder(60).toString().padLeft(2, '0')}',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        const SizedBox(height: 8),
        const Text("Audio-Hinweis abspielen"),
      ],
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String path;
  final bool autostart;
  final MediaOptions mediaOptions;
  const VideoPlayerWidget({super.key, required this.path, this.autostart = false, required this.mediaOptions});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  @override
  void initState() {
    super.initState();
    final videoFile = File(widget.path.replaceFirst('file://', ''));
    _controller = VideoPlayerController.file(videoFile);
    _initializeVideoPlayerFuture = _controller.initialize();
    _controller.setLooping(widget.mediaOptions.loop);
    if (widget.autostart) {
      _controller.play();
    }
    _controller.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(
          child: FutureBuilder(
            future: _initializeVideoPlayerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return Container(
                  constraints: const BoxConstraints(maxHeight: 400),
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  ),
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          ),
        ),
        const SizedBox(height: 24),
        if (!widget.mediaOptions.hideControls)
          Column(
            children: [
              FloatingActionButton(
                heroTag: "btnPlayPauseVideo",
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                onPressed: () {
                  setState(() {
                    if (_controller.value.position >= _controller.value.duration) {
                      _controller.seekTo(Duration.zero);
                      _controller.play();
                    } else if (_controller.value.isPlaying) {
                      _controller.pause();
                    } else {
                      _controller.play();
                    }
                  });
                },
                child: Icon(
                  _controller.value.position >= _controller.value.duration
                      ? Icons.replay
                      : _controller.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                ),
              ),
              const SizedBox(height: 16),
              Slider(
                min: 0.0,
                max: _controller.value.duration.inSeconds.toDouble(),
                value: _controller.value.position.inSeconds.toDouble(),
                onChanged: (newValue) {
                  _controller.seekTo(Duration(seconds: newValue.toInt()));
                },
                activeColor: Colors.amber,
                inactiveColor: Colors.amber.withOpacity(0.3),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_controller.value.position.inMinutes.remainder(60).toString().padLeft(2, '0')}:${_controller.value.position.inSeconds.remainder(60).toString().padLeft(2, '0')}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '${_controller.value.duration.inMinutes.remainder(60).toString().padLeft(2, '0')}:${_controller.value.duration.inSeconds.remainder(60).toString().padLeft(2, '0')}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}
//