import 'package:flutter/foundation.dart';
import '../../../data/models/hunt.dart';
import '../../../data/repositories/hunt_repository.dart';

class HuntsProvider with ChangeNotifier {
  final HuntRepository _repository = HuntRepository();
  List<Hunt> _hunts = [];
  bool isLoading = false;

  List<Hunt> get hunts => _hunts;

  Future<void> loadHunts() async {
    isLoading = true;
    notifyListeners();
    _hunts = await _repository.loadHunts();
    isLoading = false;
    notifyListeners();
  }

  Future<void> updateHunt(Hunt huntToUpdate) async {
    final index = _hunts.indexWhere((h) => h.name == huntToUpdate.name);
    if (index != -1) {
      _hunts[index] = huntToUpdate;
      await _repository.saveHunts(_hunts);
      notifyListeners();
    }
  }

  Future<void> addHunt(Hunt newHunt) async {
    _hunts.add(newHunt);
    await _repository.saveHunts(_hunts);
    notifyListeners();
  }

  Future<void> deleteHunt(Hunt huntToDelete) async {
    _hunts.removeWhere((h) => h.name == huntToDelete.name);
    await _repository.saveHunts(_hunts);
    notifyListeners();
  }

  Future<void> reloadHunts() async {
    await loadHunts();
  }
}
