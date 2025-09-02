// lib/features/admin/state/desktop_editor_provider.dart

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

  // Später werden hier noch selectedClue, selectedGeofence etc. hinzugefügt
  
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
      // TODO: Später hier die Details (Stationen, Geofences) für das untere Panel laden
      notifyListeners();
    }
  }
}