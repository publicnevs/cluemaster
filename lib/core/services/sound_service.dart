// lib/core/services/sound_service.dart

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Ein Enum, das die verschiedenen Soundeffekte in der App repräsentiert.
///
/// Die Verwendung eines Enums anstelle von rohen Strings für Sound-Dateipfade
/// erhöht die Typsicherheit und erleichtert die Wartung.
enum SoundEffect {
  /// Sound beim Start der App.
  appStart,

  /// Sound bei einem Klick auf einen Button.
  buttonClick,

  /// Sound, wenn ein neuer Hinweis freigeschaltet wird.
  clueUnlocked,

  /// Allgemeiner Erfolgs-Sound.
  success,

  /// Allgemeiner Fehler- oder Misserfolgs-Sound.
  failure,

  /// Eine Fanfare für besondere Ereignisse (z.B. Abschluss einer Mission).
  fanfare,
}

/// Ein Service zur Verwaltung und Wiedergabe von Soundeffekten.
///
/// Kapselt die Funktionalität des `just_audio`-Pakets, um das Abspielen
/// von vordefinierten Soundeffekten zu vereinfachen. Bietet auch eine
/// Möglichkeit, alle Sounds global zu deaktivieren.
class SoundService {
  final AudioPlayer _player = AudioPlayer();

  /// Wenn `true`, werden keine Sounds abgespielt.
  bool soundsDisabled = false;

  /// Spielt einen bestimmten [SoundEffect] ab.
  ///
  /// Lädt die entsprechende Audiodatei aus den Assets und spielt sie ab.
  /// Wenn [soundsDisabled] `true` ist, wird die Methode sofort beendet.
  ///
  /// - [effect]: Der [SoundEffect], der abgespielt werden soll.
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
      // Setzt die Audioquelle und startet die Wiedergabe.
      await _player.setAsset(assetPath);
      await _player.play();
    } catch (e) {
      // Fängt Fehler ab, die beim Laden oder Abspielen der Datei auftreten können.
      debugPrint("Error playing sound: $e");
    }
  }

  /// Gibt die vom [AudioPlayer] verwendeten Ressourcen frei.
  ///
  /// Diese Methode sollte aufgerufen werden, wenn der Service nicht mehr
  /// benötigt wird (z.B. im `dispose`-Aufruf eines Widgets), um
  /// Speicherlecks zu vermeiden.
  void dispose() {
    _player.dispose();
  }
}