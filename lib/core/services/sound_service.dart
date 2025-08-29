// lib/core/services/sound_service.dart

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

enum SoundEffect {
  appStart,
  buttonClick,
  clueUnlocked,
  success,
  failure,
  fanfare,
}

class SoundService {
  final AudioPlayer _player = AudioPlayer();
  bool soundsDisabled = false;

  Future<void> playSound(SoundEffect effect) async {
    if (soundsDisabled) return;

    String assetPath;
    switch (effect) {
      case SoundEffect.appStart:
        assetPath = 'assets/audio/app_start.mp3';
        break;
      case SoundEffect.buttonClick:
        assetPath = 'assets/audio/button_click.mp3';
        break;
      case SoundEffect.clueUnlocked:
        assetPath = 'assets/audio/clue_unlocked.mp3';
        break;
      case SoundEffect.success:
        assetPath = 'assets/audio/success.mp3';
        break;
      case SoundEffect.failure:
        assetPath = 'assets/audio/failure.mp3';
        break;
      case SoundEffect.fanfare:
        assetPath = 'assets/audio/fanfare.mp3';
        break;
    }
    try {
      await _player.setAsset(assetPath);
      await _player.play();
    } catch (e) {
      debugPrint("Error playing sound: $e");
    }
  }

  void dispose() {
    _player.dispose();
  }
}