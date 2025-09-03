import 'package:flutter/foundation.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/repositories/hunt_repository.dart';

/// Ein [ChangeNotifier], der den Zustand einer aktiven Schnitzeljagd verwaltet.
///
/// Dieser Provider ist verantwortlich für:
/// - Das Starten einer neuen Jagd.
/// - Das Speichern und Verfolgen des Fortschritts der aktiven Jagd.
/// - Das Bereitstellen von Informationen über die aktive Jagd und den
///   Fortschritt für die Benutzeroberfläche.
///
/// Widgets können diesen Provider abonnieren, um auf Änderungen im Zustand
/// der aktiven Jagd zu reagieren.
class ActiveHuntProvider with ChangeNotifier {
  final HuntRepository _repository = HuntRepository();

  Hunt? _activeHunt;
  HuntProgress? _activeHuntProgress;
  Set<String> _unlockedClueCodes = {};

  /// Die aktuell aktive [Hunt]. Ist `null`, wenn keine Jagd aktiv ist.
  Hunt? get activeHunt => _activeHunt;

  /// Der Fortschritt der aktuellen [Hunt]. Ist `null`, wenn keine Jagd aktiv ist.
  HuntProgress? get activeHuntProgress => _activeHuntProgress;

  /// Ein Set von freigeschalteten Hinweis-Codes für die aktive Jagd.
  Set<String> get unlockedClueCodes => _unlockedClueCodes;

  /// Gibt `true` zurück, wenn eine Jagd aktiv ist, andernfalls `false`.
  bool get isHuntActive => _activeHunt != null && _activeHuntProgress != null;

  /// Startet eine neue Schnitzeljagd.
  ///
  /// Setzt die [hunt] als aktive Jagd, initialisiert den Fortschritt und
  /// speichert den anfänglichen Zustand.
  ///
  /// - [hunt]: Die [Hunt], die gestartet werden soll.
  Future<void> startHunt(Hunt hunt) async {
    _activeHunt = hunt;
    _unlockedClueCodes = {'STARTX'}; // 'STARTX' ist oft der erste Code.
    _activeHuntProgress = HuntProgress(
      huntName: hunt.name,
      startTime: DateTime.now(),
      collectedItemIds: hunt.startingItemIds.toSet(),
    );

    // Speichert den initialen Fortschritt.
    await _saveProgress();
    notifyListeners();
  }

  /// Speichert den aktuellen Fortschritt der Jagd.
  ///
  /// Lädt den gesamten Fortschritt, aktualisiert den Eintrag für die
  /// aktuelle Jagd und speichert ihn wieder.
  Future<void> _saveProgress() async {
    if (_activeHuntProgress != null) {
      final allProgress = await _repository.loadOngoingProgress();
      allProgress[_activeHuntProgress!.huntName] = _activeHuntProgress!;
      await _repository.saveOngoingProgress(allProgress);
    }
  }
}