import 'package:flutter/foundation.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/repositories/hunt_repository.dart';

class ActiveHuntProvider with ChangeNotifier {
  final HuntRepository _repository = HuntRepository();

  Hunt? _activeHunt;
  HuntProgress? _activeHuntProgress;
  Set<String> _unlockedClueCodes = {};

  Hunt? get activeHunt => _activeHunt;
  HuntProgress? get activeHuntProgress => _activeHuntProgress;
  Set<String> get unlockedClueCodes => _unlockedClueCodes;

  bool get isHuntActive => _activeHunt != null && _activeHuntProgress != null;

  Future<void> startHunt(Hunt hunt) async {
    _activeHunt = hunt;
    _unlockedClueCodes = {'STARTX'};
    _activeHuntProgress = HuntProgress(
      huntName: hunt.name,
      startTime: DateTime.now(),
      collectedItemIds: hunt.startingItemIds.toSet(),
    );
    
    // Save the initial progress
    await _saveProgress();
    notifyListeners();
  }

  Future<void> _saveProgress() async {
    if (_activeHuntProgress != null) {
      final allProgress = await _repository.loadOngoingProgress();
      allProgress[_activeHuntProgress!.huntName] = _activeHuntProgress!;
      await _repository.saveOngoingProgress(allProgress);
    }
  }
}