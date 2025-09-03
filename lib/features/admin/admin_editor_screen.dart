// lib/features/admin/state/desktop_editor_provider.dart

import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';
import '../../../data/models/item.dart';
import '../../../data/repositories/hunt_repository.dart';

/// Ein [ChangeNotifier], der den Zustand für den Desktop-Editor verwaltet.
///
/// Dieser Provider ist zentral für die Desktop-Ansicht und hält den Zustand
/// für die Liste aller Jagden sowie die aktuell ausgewählte Jagd, den
/// Hinweis, den Geofence oder das Item. Er dient als einzige Quelle der
/// Wahrheit für die Auswahl im Editor.
class DesktopEditorProvider with ChangeNotifier {
  final HuntRepository _huntRepository = HuntRepository();

  List<Hunt> _hunts = [];
  /// Die Liste aller verfügbaren Jagden.
  List<Hunt> get hunts => _hunts;

  Hunt? _selectedHunt;
  /// Die aktuell im Editor ausgewählte Jagd.
  Hunt? get selectedHunt => _selectedHunt;

  Clue? _selectedClue;
  /// Der aktuell im Editor ausgewählte Hinweis.
  Clue? get selectedClue => _selectedClue;

  GeofenceTrigger? _selectedGeofence;
  /// Der aktuell im Editor ausgewählte Geofence.
  GeofenceTrigger? get selectedGeofence => _selectedGeofence;

  Item? _selectedItem;
  /// Das aktuell im Editor ausgewählte Item.
  Item? get selectedItem => _selectedItem;
  
  bool _isLoading = false;
  /// Gibt an, ob gerade Daten geladen werden.
  bool get isLoading => _isLoading;

  /// Erstellt eine Instanz von [DesktopEditorProvider] und lädt sofort die Jagden.
  DesktopEditorProvider() {
    loadHunts();
  }

  /// Lädt alle Jagden aus dem [HuntRepository].
  Future<void> loadHunts() async {
    _isLoading = true;
    notifyListeners();
    
    _hunts = await _huntRepository.loadHunts();
    
    _isLoading = false;
    notifyListeners();
  }

  /// Wählt eine Jagd aus und setzt die Auswahl für untergeordnete Elemente zurück.
  ///
  /// - [hunt]: Die auszuwählende [Hunt].
  void selectHunt(Hunt hunt) {
    if (_selectedHunt?.name != hunt.name) {
      _selectedHunt = hunt;
      // Setzt alle anderen Auswahlen zurück, um einen konsistenten Zustand zu gewährleisten.
      _selectedClue = null; 
      _selectedGeofence = null;
      _selectedItem = null;
      notifyListeners();
    }
  }

  /// Wählt eine Jagd anhand ihres Namens aus.
  ///
  /// - [name]: Der Name der auszuwählenden Jagd.
  void selectHuntByName(String name) {
    try {
      final huntToSelect = _hunts.firstWhere((h) => h.name == name);
      selectHunt(huntToSelect);
    } catch (e) {
      debugPrint("Konnte die neu erstellte Mission '$name' nicht finden zum Auswählen.");
    }
  }

  /// Wählt einen Hinweis aus und deaktiviert andere Auswahlen.
  ///
  /// - [clue]: Der auszuwählende [Clue].
  void selectClue(Clue clue) {
    _selectedClue = clue;
    _selectedGeofence = null;
    _selectedItem = null;
    notifyListeners();
  }

  /// Wählt einen Geofence aus und deaktiviert andere Auswahlen.
  ///
  /// - [geofence]: Der auszuwählende [GeofenceTrigger].
  void selectGeofence(GeofenceTrigger geofence) {
    _selectedGeofence = geofence;
    _selectedClue = null;
    _selectedItem = null;
    notifyListeners();
  }

  /// Wählt ein Item aus und deaktiviert andere Auswahlen.
  ///
  /// - [item]: Das auszuwählende [Item].
  void selectItem(Item item) {
    _selectedItem = item;
    _selectedClue = null;
    _selectedGeofence = null;
    notifyListeners();
  }
}