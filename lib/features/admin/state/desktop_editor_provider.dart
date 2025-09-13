// lib/features/admin/state/desktop_editor_provider.dart

import 'package:flutter/material.dart';
import '../../../core/services/import_export_service.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';
import '../../../data/models/item.dart';
import '../../../data/repositories/hunt_repository.dart';
import 'hunt_provider.dart';

class DesktopEditorProvider with ChangeNotifier {
  final HuntRepository _huntRepository = HuntRepository();
  final ImportExportService _importExportService = ImportExportService();

  List<Hunt> _hunts = [];
  List<Hunt> get hunts => _hunts;

  Hunt? _selectedHunt;
  Hunt? get selectedHunt => _selectedHunt;

  Clue? _selectedClue;
  Clue? get selectedClue => _selectedClue;

  GeofenceTrigger? _selectedGeofence;
  GeofenceTrigger? get selectedGeofence => _selectedGeofence;

  Item? _selectedItem;
  Item? get selectedItem => _selectedItem;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String _filterText = '';
  String get filterText => _filterText;

  // NEU: Zustand für die Sichtbarkeit des Bibliotheks-Browsers
  bool _isLibraryBrowserVisible = false;
  bool get isLibraryBrowserVisible => _isLibraryBrowserVisible;

  DesktopEditorProvider() {
    loadHunts();
  }
  
  void setFilterText(String text) {
    _filterText = text.toLowerCase();
    notifyListeners();
  }

  // NEU: Methode zum Umschalten der Sichtbarkeit
  void toggleLibraryBrowser() {
    _isLibraryBrowserVisible = !_isLibraryBrowserVisible;
    notifyListeners();
  }

  Future<void> loadHunts() async {
    _isLoading = true;
    notifyListeners();
    
    _hunts = await _huntRepository.loadHunts();
    
    if (_hunts.isNotEmpty && _selectedHunt == null) {
      selectHunt(_hunts.first);
    }
    
    _isLoading = false;
    notifyListeners();
  }

  void selectHunt(Hunt hunt) {
    if (_selectedHunt?.name != hunt.name) {
      _selectedHunt = hunt;
      _selectedClue = null; 
      _selectedGeofence = null;
      _selectedItem = null;
      _isLibraryBrowserVisible = false; // Browser bei Missionswechsel ausblenden
      notifyListeners();
    }
  }

  void selectHuntByName(String name) {
    try {
      final huntToSelect = _hunts.firstWhere((h) => h.name == name);
      selectHunt(huntToSelect);
    } catch (e) {
      debugPrint("Konnte die neu erstellte Mission '$name' nicht finden zum Auswählen.");
    }
  }

  void selectClue(Clue? clue) {
    _selectedClue = clue;
    _selectedGeofence = null;
    _selectedItem = null;
    _isLibraryBrowserVisible = false; // Browser bei Elementwechsel ausblenden
    notifyListeners();
  }

  void selectGeofence(GeofenceTrigger? geofence) {
    _selectedGeofence = geofence;
    _selectedClue = null;
    _selectedItem = null;
    _isLibraryBrowserVisible = false;
    notifyListeners();
  }

  void selectItem(Item? item) {
    _selectedItem = item;
    _selectedClue = null;
    _selectedGeofence = null;
    _isLibraryBrowserVisible = false;
    notifyListeners();
  }

  void deleteSelectedItem(HuntProvider huntProvider) {
    if (_selectedItem != null) {
      huntProvider.deleteItem(_selectedItem!.id);
      selectItem(null);
    }
  }

  void deleteSelectedGeofence(HuntProvider huntProvider) {
    if (_selectedGeofence != null) {
      huntProvider.deleteGeofence(_selectedGeofence!.id);
      selectGeofence(null);
    }
  }

  Future<void> importHunt(BuildContext context) async {
    final result = await _importExportService.importHunt();
    if (context.mounted) {
       if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Import abgebrochen.')),
        );
      } else if (result == "ERROR") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Fehler: Die Datei konnte nicht importiert werden.'),
              backgroundColor: Colors.red),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Mission "$result" erfolgreich importiert.'),
              backgroundColor: Colors.green),
        );
        await loadHunts();
      }
    }
  }

  Future<void> exportHunt(BuildContext context) async {
    if (_selectedHunt == null) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keine Mission zum Exportieren ausgewählt.')),
      );
      return;
    }
    try {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${_selectedHunt!.name}" wird exportiert...'),
        ),
      );
      await _importExportService.exportHunt(_selectedHunt!, context);
    } catch (e) {
       if (context.mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export fehlgeschlagen: $e'), backgroundColor: Colors.red),
        );
       }
    }
  }
}
