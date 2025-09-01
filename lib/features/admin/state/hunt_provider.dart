// lib/features/admin/state/hunt_provider.dart

import 'package:flutter/foundation.dart';
import '../../../core/services/ai_prompt_library.dart';
import '../../../core/services/code_generator_service.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/hunt.dart';
import '../../../data/models/item.dart';
import '../../../data/repositories/hunt_repository.dart';

/// A provider for managing the state of a single hunt during editing.
///
/// This class centralizes the logic for modifying a hunt and notifies
/// listeners when the hunt data changes.
class HuntProvider with ChangeNotifier {
  final HuntRepository _huntRepository = HuntRepository();

  late Hunt _hunt;
  Hunt get hunt => _hunt;

  Set<String> _deadEndCodes = {};
  Set<String> get deadEndCodes => _deadEndCodes;

  Set<String> _unreachableCodes = {};
  Set<String> get unreachableCodes => _unreachableCodes;

  /// Loads a hunt into the provider and performs initial validation.
  void loadHunt(Hunt hunt) {
    _hunt = hunt;
    ensureClueOrder();
    validateStations();
  }

  // --- Station & Clue Logic ---

  /// Ensures the clue order is consistent with the clues in the hunt.
  void ensureClueOrder() {
    final clueKeys = _hunt.clues.keys.toSet();
    final orderKeys = _hunt.clueOrder.toSet();

    if (clueKeys.length != orderKeys.length ||
        !clueKeys.containsAll(orderKeys)) {
      final sortedKeys = clueKeys.toList()
        ..sort((a, b) {
          if (a.toUpperCase() == 'STARTX') return -1;
          if (b.toUpperCase() == 'STARTX') return 1;
          if (a.toUpperCase() == 'FINALE') return 1;
          if (b.toUpperCase() == 'FINALE') return -1;
          return a.compareTo(b);
        });

      final hasStart = sortedKeys.any((k) => k.toUpperCase() == 'STARTX');
      final hasFinale = sortedKeys.any((k) => k.toUpperCase() == 'FINALE');

      if (hasStart) {
        sortedKeys.removeWhere((k) => k.toUpperCase() == 'STARTX');
        sortedKeys.insert(0, 'STARTX');
      }
      if (hasFinale) {
        sortedKeys.removeWhere((k) => k.toUpperCase() == 'FINALE');
        sortedKeys.add('FINALE');
      }

      _hunt.clueOrder.clear();
      _hunt.clueOrder.addAll(sortedKeys);
    }
  }

  /// Validates all stations to find dead ends and unreachable stations.
  void validateStations() {
    final clues = _hunt.clues;
    final allCodes = clues.keys.toList();
    final allTargets = <String>{};

    for (var code in allCodes) {
      final clue = clues[code]!;
      if (clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty) {
        allTargets.add(clue.nextClueCode!);
      }
      if (clue.decisionNextClueCodes != null) {
        allTargets
            .addAll(clue.decisionNextClueCodes!.where((c) => c.isNotEmpty));
      }
    }

    _deadEndCodes = allCodes.where((code) {
      final clue = clues[code]!;
      final hasNoTarget =
          (clue.nextClueCode == null || clue.nextClueCode!.isEmpty) &&
              (clue.decisionNextClueCodes == null ||
                  clue.decisionNextClueCodes!.every((c) => c.isEmpty));
      return !clue.isFinalClue && hasNoTarget;
    }).toSet();

    _unreachableCodes = allCodes
        .where((code) =>
            !allTargets.contains(code) && code.toUpperCase() != 'STARTX')
        .toSet();

    notifyListeners();
  }

  /// Adds a new station to the end of the hunt.
  void addNewStationToEnd() {
    final finaleIndex =
        _hunt.clueOrder.indexWhere((c) => c.toUpperCase() == 'FINALE');
    insertNewStation(
        finaleIndex != -1 ? finaleIndex : _hunt.clueOrder.length);
  }

  /// Inserts a new station at a specific index.
  void insertNewStation(int index) {
    final newCode =
        CodeGeneratorService.generateUniqueCode(_hunt.clues.keys.toList());
    final newClue = Clue(
        code: newCode,
        name: 'Neue Station',
        type: 'text',
        content: 'Inhalt...');
    _hunt.clues[newCode] = newClue;
    _hunt.clueOrder.insert(index, newCode);
    saveChanges();
    notifyListeners();
  }
  
  // AKTUALISIERT: Diese Methode verknüpft jetzt automatisch den Pfad neu.
  /// Deletes a station from the hunt and re-links the path.
  void deleteStation(String code) {
    final clueToDelete = _hunt.clues[code];
    if (clueToDelete == null) return;
  
    // Finde die Station, die auf die zu löschende Station zeigt
    final predecessor = _hunt.clues.values.firstWhere(
      (c) => c.nextClueCode == code,
      orElse: () => Clue(code: '', type: 'text', content: ''), // leeres Clue als Fallback
    );

    // Wenn ein Vorgänger existiert, aktualisiere seinen nextClueCode
    if (predecessor.code.isNotEmpty) {
      _hunt.clues[predecessor.code] = predecessor.copyWith(nextClueCode: clueToDelete.nextClueCode);
    }
  
    // Entferne die Station
    _hunt.clues.remove(code);
    _hunt.clueOrder.remove(code);
  
    saveChanges();
    notifyListeners();
  }


  /// Duplicates a station.
  void duplicateStation(Clue clueToDuplicate) {
    final newCode =
        CodeGeneratorService.generateUniqueCode(_hunt.clues.keys.toList());
    final clueJson = clueToDuplicate.toJson();
    clueJson['name'] = '${clueToDuplicate.name ?? clueToDuplicate.code} (Kopie)';
    final newClue = Clue.fromJson(newCode, clueJson);

    final originalIndex = _hunt.clueOrder.indexOf(clueToDuplicate.code);
    _hunt.clues[newCode] = newClue;
    _hunt.clueOrder.insert(originalIndex + 1, newCode);
    saveChanges();
    notifyListeners();
  }

  /// Handles the reordering of stations in the list.
  void onReorder(int oldIndex, int newIndex) {
    final finalIndex = _hunt.clueOrder.length - 1;
    if (oldIndex == 0 || oldIndex == finalIndex) return;
    if (newIndex == 0 || newIndex > finalIndex) return;

    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final item = _hunt.clueOrder.removeAt(oldIndex);
    _hunt.clueOrder.insert(newIndex, item);
    saveChanges();
    notifyListeners();
  }

  void updateClueName(String clueCode, String newName) {
    if (_hunt.clues.containsKey(clueCode)) {
      final clue = _hunt.clues[clueCode]!;
      final clueJson = clue.toJson();
      clueJson['name'] = newName;
      final updatedClue = Clue.fromJson(clue.code, clueJson);
      _hunt.clues[clue.code] = updatedClue;
      saveChanges();
    }
  }

  void updateNextClueCode(String clueCode, String? nextClueCode) {
    if (_hunt.clues.containsKey(clueCode)) {
      final clue = _hunt.clues[clueCode]!;
      final clueJson = clue.toJson();
      clueJson['nextClueCode'] = nextClueCode;
      final updatedClue = Clue.fromJson(clue.code, clueJson);
      _hunt.clues[clue.code] = updatedClue;
      saveChanges();
    }
  }

  void updateClue(String oldCode, Map<String, Clue> updatedClueMap) {
    final newCode = updatedClueMap.keys.first;
    final updatedClue = updatedClueMap.values.first;

    if (newCode != oldCode) {
      _hunt.clues.remove(oldCode);
      final index = _hunt.clueOrder.indexOf(oldCode);
      if (index != -1) {
        _hunt.clueOrder[index] = newCode;
      }
    }
    _hunt.clues[newCode] = updatedClue;
    saveChanges();
  }

  // NEU: Weist einer Station GPS-Koordinaten zu.
  /// Assigns real-world GPS coordinates to a station.
  void assignGpsToStation(String code, double latitude, double longitude) {
    final clue = _hunt.clues[code];
    if (clue == null) return;
  
    _hunt.clues[code] = clue.copyWith(latitude: latitude, longitude: longitude);
    saveChanges();
    notifyListeners();
  }

  // NEU: Fügt eine Station nach einer Ziel-Station ein.
  /// Inserts a new station after a target station in the order.
  void insertStationAfter(String targetCode, String newStationCode) {
    final targetClue = _hunt.clues[targetCode];
    final newClue = _hunt.clues[newStationCode];
    if (targetClue == null || newClue == null) return;

    final successorCode = targetClue.nextClueCode;

    // 1. Verknüpfe Ziel-Station mit neuer Station
    _hunt.clues[targetCode] = targetClue.copyWith(nextClueCode: newStationCode);
    // 2. Verknüpfe neue Station mit dem ursprünglichen Nachfolger
    _hunt.clues[newStationCode] = newClue.copyWith(nextClueCode: successorCode);
    // 3. Füge neue Station in die Reihenfolge ein
    final targetIndex = _hunt.clueOrder.indexOf(targetCode);
    _hunt.clueOrder.insert(targetIndex + 1, newStationCode);

    saveChanges();
    notifyListeners();
  }
  
  // NEU: Fügt eine Station vor einer Ziel-Station ein.
  /// Inserts a new station before a target station in the order.
  void insertStationBefore(String targetCode, String newStationCode) {
    final newClue = _hunt.clues[newStationCode];
    if (newClue == null) return;

    // Finde den Vorgänger der Ziel-Station
    final predecessor = _hunt.clues.values.firstWhere(
      (c) => c.nextClueCode == targetCode,
      orElse: () => Clue(code: '', type: 'text', content: ''),
    );

    // 1. Verknüpfe Vorgänger mit neuer Station
    if (predecessor.code.isNotEmpty) {
      _hunt.clues[predecessor.code] = predecessor.copyWith(nextClueCode: newStationCode);
    }
    // 2. Verknüpfe neue Station mit der Ziel-Station
    _hunt.clues[newStationCode] = newClue.copyWith(nextClueCode: targetCode);
    // 3. Füge neue Station in die Reihenfolge ein
    final targetIndex = _hunt.clueOrder.indexOf(targetCode);
    _hunt.clueOrder.insert(targetIndex, newStationCode);

    saveChanges();
    notifyListeners();
  }


  Future<void> updateHuntSettings(
    String newName,
    String? briefingText,
    String? briefingImagePath,
    int? newTargetTimeInMinutes,
    bool? newAllowRiddleSkips,
    bool? newShowDashboard,
    String? newArchetype, // New parameter
    String? newAgeGroup, // New parameter
    String? newAiSystemPrompt, // New parameter
    List<String>? newSelectedModifiers, // New parameter
    String? newAiLanguage, // New parameter
    String? newThemeId, // NEW parameter
    bool? newHintsEnabled,
    int? newHintDelayInSeconds,
    bool? newHintDeductsPoints,
    int? newHintPointDeduction,
    String? newBriefingAudioContentPath,
    bool? newBriefingAudioLoop,
    double? newBriefingAudioVolume,
  ) async {
        _hunt = Hunt(
      name: newName,
      briefingText: briefingText,
      briefingImageUrl: briefingImagePath,
      briefingAudioContentPath: newBriefingAudioContentPath ?? _hunt.briefingAudioContentPath,
      briefingAudioLoop: newBriefingAudioLoop ?? _hunt.briefingAudioLoop,
      briefingAudioVolume: newBriefingAudioVolume ?? _hunt.briefingAudioVolume,
      clues: _hunt.clues,
      items: _hunt.items,
      startingItemIds: _hunt.startingItemIds,
      geofenceTriggers: _hunt.geofenceTriggers,
      clueOrder: _hunt.clueOrder,
      allowRiddleSkips: newAllowRiddleSkips ?? _hunt.allowRiddleSkips,
      showDashboard: newShowDashboard ?? _hunt.showDashboard,
      primaryColorHex: _hunt.primaryColorHex,
      fontFamily: _hunt.fontFamily,
      targetTimeInMinutes: newTargetTimeInMinutes ?? _hunt.targetTimeInMinutes,
      archetype: newArchetype ?? _hunt.archetype, // Use new parameter
      ageGroup: newAgeGroup ?? _hunt.ageGroup, // Use new parameter
      aiSystemPrompt: newAiSystemPrompt ?? _hunt.aiSystemPrompt, // Use new parameter
      selectedModifiers: newSelectedModifiers ?? _hunt.selectedModifiers, // Use new parameter
      aiLanguage: newAiLanguage ?? _hunt.aiLanguage, // Use new parameter
      themeId: newThemeId ?? _hunt.themeId, // NEW parameter
      hintsEnabled: newHintsEnabled ?? _hunt.hintsEnabled,
      hintDelayInSeconds: newHintDelayInSeconds ?? _hunt.hintDelayInSeconds,
      hintDeductsPoints: newHintDeductsPoints ?? _hunt.hintDeductsPoints,
      hintPointDeduction: newHintPointDeduction ?? _hunt.hintPointDeduction,
    );
    await saveChanges();
  }

  Future<void> updateShowDashboard(bool showDashboard) async {
    await updateHuntSettings(
      _hunt.name,
      _hunt.briefingText,
      _hunt.briefingImageUrl,
      _hunt.targetTimeInMinutes,
      _hunt.allowRiddleSkips,
      showDashboard,
      _hunt.archetype, // Pass existing archetype
      _hunt.ageGroup, // Pass existing ageGroup
      _hunt.aiSystemPrompt, // Pass existing aiSystemPrompt
      _hunt.selectedModifiers, // Pass existing selectedModifiers
      _hunt.aiLanguage, // Pass existing aiLanguage
      _hunt.themeId, // Pass existing themeId
      _hunt.hintsEnabled,
      _hunt.hintDelayInSeconds,
      _hunt.hintDeductsPoints,
      _hunt.hintPointDeduction,
      _hunt.briefingAudioContentPath,
      _hunt.briefingAudioLoop,
      _hunt.briefingAudioVolume,
    );
  }

  Future<void> updateAllowRiddleSkips(bool allowSkips) async {
    await updateHuntSettings(
      _hunt.name,
      _hunt.briefingText,
      _hunt.briefingImageUrl,
      _hunt.targetTimeInMinutes,
      allowSkips, // The new value
      _hunt.showDashboard,
      _hunt.archetype,
      _hunt.ageGroup,
      _hunt.aiSystemPrompt,
      _hunt.selectedModifiers,
      _hunt.aiLanguage,
      _hunt.themeId,
      _hunt.hintsEnabled,
      _hunt.hintDelayInSeconds,
      _hunt.hintDeductsPoints,
      _hunt.hintPointDeduction,
      _hunt.briefingAudioContentPath,
      _hunt.briefingAudioLoop,
      _hunt.briefingAudioVolume,
    );
  }

  Future<void> updateGeofences(List<GeofenceTrigger> newTriggers) async {
    _hunt = Hunt(
      name: _hunt.name,
      clues: _hunt.clues,
      briefingText: _hunt.briefingText,
      briefingImageUrl: _hunt.briefingImageUrl,
      targetTimeInMinutes: _hunt.targetTimeInMinutes,
      items: _hunt.items,
      startingItemIds: _hunt.startingItemIds,
      clueOrder: _hunt.clueOrder,
      primaryColorHex: _hunt.primaryColorHex,
      fontFamily: _hunt.fontFamily,
      allowRiddleSkips: _hunt.allowRiddleSkips,
      geofenceTriggers: newTriggers,
    );
    await saveChanges();
  }
  
  Future<Hunt> createNewHunt(
    String name, {
    required String archetype,
    required String ageGroup,
    required int numberOfStations,
    List<String>? selectedModifiers,
    String? aiLanguage,
    List<String>? existingCodes,
  }) async {
    final aiSystemPrompt = AiPromptLibrary.generateSystemPrompt(
      archetype: archetype,
      ageGroup: ageGroup,
      selectedModifiers: selectedModifiers,
    );

    final Map<String, Clue> clues = {};
    final List<String> clueOrder = [];
    final allExistingCodes = existingCodes ?? [];

    final intermediateCodes = List.generate(
        numberOfStations - 2, 
        (i) => 'STN${(i + 1).toString().padLeft(3, '0')}');

    final firstStationCode =
        intermediateCodes.isNotEmpty ? intermediateCodes.first : 'FINALE';
    clues['STARTX'] = Clue(
      code: 'STARTX',
      name: 'Startpunkt',
      type: 'text',
      content: 'Willkommen zur Mission!',
      nextClueCode: firstStationCode,
    );
    clueOrder.add('STARTX');

    for (int i = 0; i < intermediateCodes.length; i++) {
      final currentCode = intermediateCodes[i];
      final nextClueCode = (i < intermediateCodes.length - 1)
          ? intermediateCodes[i + 1]
          : 'FINALE';
      clues[currentCode] = Clue(
        code: currentCode,
        name: 'Station ${i + 1}',
        type: 'text',
        content: 'Inhalt für Station ${i + 1}.',
        nextClueCode: nextClueCode,
      );
      clueOrder.add(currentCode);
    }

    clues['FINALE'] = Clue(
      code: 'FINALE',
      name: 'Das Ziel',
      type: 'text',
      content: 'Herzlichen Glückwunsch! Du hast das Ziel erreicht.',
      isFinalClue: true,
    );
    clueOrder.add('FINALE');

    final newHunt = Hunt(
      name: name,
      archetype: archetype,
      ageGroup: ageGroup,
      aiSystemPrompt: aiSystemPrompt,
      selectedModifiers: selectedModifiers,
      aiLanguage: aiLanguage,
      targetTimeInMinutes: 15,
      clues: clues,
      clueOrder: clueOrder,
    );
    final allHunts = await _huntRepository.loadHunts();
    allHunts.add(newHunt);
    await _huntRepository.saveHunts(allHunts);
    return newHunt;
  }

  // --- Saving ---

  /// Updates the hunt's items and starting item IDs and saves changes.
  Future<void> updateHuntItems(Map<String, Item> newItems, List<String> newStartingItemIds) async {
    _hunt = Hunt(
      name: _hunt.name,
      clues: _hunt.clues,
      briefingText: _hunt.briefingText,
      briefingImageUrl: _hunt.briefingImageUrl,
      targetTimeInMinutes: _hunt.targetTimeInMinutes,
      items: newItems, // Updated items
      startingItemIds: newStartingItemIds, // Updated starting item IDs
      geofenceTriggers: _hunt.geofenceTriggers,
      clueOrder: _hunt.clueOrder,
      primaryColorHex: _hunt.primaryColorHex,
      fontFamily: _hunt.fontFamily,
      allowRiddleSkips: _hunt.allowRiddleSkips,
      showDashboard: _hunt.showDashboard,
      archetype: _hunt.archetype,
      ageGroup: _hunt.ageGroup,
      aiSystemPrompt: _hunt.aiSystemPrompt,
      selectedModifiers: _hunt.selectedModifiers,
      aiLanguage: _hunt.aiLanguage, // Pass existing aiLanguage
    );
    await saveChanges();
  }

  void importItemsToHunt(List<Item> itemsToCopy) {
    for (var item in itemsToCopy) {
      final itemCopy = Item.fromJson(item.toJson());

      final newId = CodeGeneratorService.generateUniqueCode(_hunt.items.keys.toList());

      final newItem = Item(
        id: newId,
        name: itemCopy.name,
        description: itemCopy.description,
        thumbnailPath: itemCopy.thumbnailPath,
        contentType: itemCopy.contentType,
        content: itemCopy.content,
        examineText: itemCopy.examineText,
        itemCategory: itemCopy.itemCategory,
      );

      _hunt.items[newItem.id] = newItem;
    }
    saveChanges();
    notifyListeners();
  }

  /// Saves all changes made to the hunt.
  Future<void> saveChanges() async {
    final allHunts = await _huntRepository.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == _hunt.name);
    if (index != -1) {
      final huntToSave = Hunt.fromJson(_hunt.toJson());
      allHunts[index] = huntToSave;
      await _huntRepository.saveHunts(allHunts);
    }
    validateStations();
  }
}