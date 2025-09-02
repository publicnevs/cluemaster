// lib/features/admin/state/desktop_editor_provider.dart

import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';
import '../../../data/models/item.dart';
import '../../../data/repositories/hunt_repository.dart';

class DesktopEditorProvider with ChangeNotifier {
  final HuntRepository _huntRepository = HuntRepository();

  List<Hunt> _hunts = [];
  List<Hunt> get hunts => _hunts;

  Hunt? _selectedHunt;
  Hunt? get selectedHunt => _selectedHunt;

  Clue? _selectedClue;
  Clue? get selectedClue => _selectedClue;

  // NEU: Zustand für ausgewählten Geofence
  GeofenceTrigger? _selectedGeofence;
  GeofenceTrigger? get selectedGeofence => _selectedGeofence;

  // NEU: Zustand für ausgewähltes Item
  Item? _selectedItem;
  Item? get selectedItem => _selectedItem;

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
      // Setzt alles andere zurück, wenn eine neue Mission gewählt wird
      _selectedClue = null;
      _selectedGeofence = null;
      _selectedItem = null;
      notifyListeners();
    }
  }

  // Wählt eine Station aus und hebt die Auswahl der anderen Elemente auf
  void selectClue(Clue clue) {
    _selectedClue = clue;
    _selectedGeofence = null;
    _selectedItem = null;
    notifyListeners();
  }

  // NEU: Wählt einen Geofence aus
  void selectGeofence(GeofenceTrigger geofence) {
    _selectedGeofence = geofence;
    _selectedClue = null;
    _selectedItem = null;
    notifyListeners();
  }

  // NEU: Wählt ein Item aus
  void selectItem(Item item) {
    _selectedItem = item;
    _selectedClue = null;
    _selectedGeofence = null;
    notifyListeners();
  }
}