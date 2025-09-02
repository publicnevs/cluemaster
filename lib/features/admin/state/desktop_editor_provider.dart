import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';
import '../../../data/repositories/hunt_repository.dart';

class DesktopEditorProvider with ChangeNotifier {
  final HuntRepository _huntRepository = HuntRepository();

  List<Hunt> _hunts = [];
  List<Hunt> get hunts => _hunts;

  Hunt? _selectedHunt;
  Hunt? get selectedHunt => _selectedHunt;

  Clue? _selectedClue;
  Clue? get selectedClue => _selectedClue;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  DesktopEditorProvider() {
    loadHunts();
  }

  Future<void> loadHunts() async {
    _isLoading = true;
    notifyListeners();
    
    _hunts = await _huntRepository.loadHunts();
    
    _isLoading = false;
    notifyListeners();
  }

  void selectHunt(Hunt hunt) {
    if (_selectedHunt?.name != hunt.name) {
      _selectedHunt = hunt;
      _selectedClue = null; 
      notifyListeners();
    }
  }

  void selectClue(Clue clue) {
    if (_selectedClue?.code != clue.code) {
      _selectedClue = clue;
      notifyListeners();
    }
  }
}

