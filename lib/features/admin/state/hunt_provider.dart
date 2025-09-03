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

  /// Adds a new, empty geofence trigger to the mission.
  GeofenceTrigger addNewGeofence() {
    final newId = CodeGeneratorService.generateUniqueCode(
      _hunt.geofenceTriggers.map((t) => t.id).toList(),
    );
    final newTrigger = GeofenceTrigger(
      id: newId,
      latitude: 0, // Default coordinates
      longitude: 0,
      radius: 20,
      message: 'Du hast einen neuen Ort entdeckt!',
    );
    _hunt.geofenceTriggers.add(newTrigger);
    saveChanges();
    notifyListeners();
    return newTrigger;
  }

  /// Adds a new, empty item to the mission.
  Item addNewItem() {
    final newId = CodeGeneratorService.generateUniqueCode(
      _hunt.items.keys.toList(),
    );
    final newItem = Item(
      id: newId,
      name: 'Neues Item',
      thumbnailPath: 'assets/items/placeholder.png',
      contentType: ItemContentType.image,
      content: 'assets/images/placeholder.png', // Placeholder content
      description: 'Eine Beschreibung für das neue Item.',
    );
    _hunt.items[newId] = newItem;
    saveChanges();
    notifyListeners();
    return newItem;
  }

  // --- Station & Clue Logic ---

  /// Ensures the clue order is consistent with the clues in the hunt.
  void ensureClueOrder() {
    final clueKeys = _hunt.clues.keys.toSet();
    final orderKeys = _hunt.clueOrder.toSet();

    if (clueKeys.length != orderKeys.length ||
        !clueKeys.containsAll(orderKeys)) {
      final sortedKeys = clueKeys.toList();
      sortedKeys.sort((a, b) {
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
  
  /// Deletes a station from the hunt and re-links the path.
  void deleteStation(String code) {
    final clueToDelete = _hunt.clues[code];
    if (clueToDelete == null) return;
  
    final predecessor = _hunt.clues.values.firstWhere(
      (c) => c.nextClueCode == code,
      orElse: () => Clue(code: '', type: 'text', content: ''),
    );

    if (predecessor.code.isNotEmpty) {
      _hunt.clues[predecessor.code] = predecessor.copyWith(nextClueCode: clueToDelete.nextClueCode);
    }
  
    _hunt.clues.remove(code);
    _hunt.clueOrder.remove(code);
  
    saveChanges();
    notifyListeners();
  }

  /// Deletes an item from the hunt and all references to it.
  void deleteItem(String itemId) {
    _hunt.items.remove(itemId);
    _hunt.startingItemIds.remove(itemId);

    _hunt.clues.forEach((code, clue) {
      final updatedRewards = List<Reward>.from(clue.rewards)
        ..removeWhere((r) => r.itemId == itemId);
      final updatedItemsToRemove = List<String>.from(clue.itemsToRemove)
        ..remove(itemId);
      final updatedInteractions = List<ItemInteraction>.from(clue.itemInteractions)
        ..removeWhere((i) => i.itemId == itemId);
      final updatedRequiredItemId = clue.requiredItemId == itemId ? null : clue.requiredItemId;

      _hunt.clues[code] = clue.copyWith(
        rewards: updatedRewards,
        itemsToRemove: updatedItemsToRemove,
        itemInteractions: updatedInteractions,
        requiredItemId: updatedRequiredItemId,
      );
    });

    saveChanges();
    notifyListeners();
  }

  /// Deletes a geofence trigger from the hunt.
  void deleteGeofence(String triggerId) {
    _hunt.geofenceTriggers.removeWhere((trigger) => trigger.id == triggerId);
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

  /// Updates only the name of a specific clue.
  void updateClueName(String clueCode, String newName) {
    if (_hunt.clues.containsKey(clueCode)) {
      _hunt.clues[clueCode] = _hunt.clues[clueCode]!.copyWith(name: newName);
      saveChanges();
      // No notifyListeners needed if only name changes and UI reacts via controller.
    }
  }

  /// **NEU:** Updates only the next clue code for a specific clue.
  /// This is more performant than updating the entire clue object.
  void updateNextClueCode(String clueCode, String? nextClueCode) {
    if (_hunt.clues.containsKey(clueCode)) {
      _hunt.clues[clueCode] = _hunt.clues[clueCode]!.copyWith(nextClueCode: nextClueCode);
      saveChanges();
      notifyListeners(); // Notify to rebuild the flowchart painter
    }
  }

  /// Updates a full clue, handling potential code changes.
  void updateClue(String oldCode, Clue updatedClue) {
    final newCode = updatedClue.code;
    
    // If the code has changed, we need to update references
    if (newCode != oldCode) {
      // 1. Remove the old clue
      _hunt.clues.remove(oldCode);

      // 2. Update the order list
      final index = _hunt.clueOrder.indexOf(oldCode);
      if (index != -1) {
        _hunt.clueOrder[index] = newCode;
      }

      // 3. Update any other clues that pointed to the old code
      final pointingClues = _hunt.clues.values.where(
        (c) => c.nextClueCode == oldCode || (c.decisionNextClueCodes?.contains(oldCode) ?? false)
      ).toList();

      for (var pointingClue in pointingClues) {
         if (pointingClue.nextClueCode == oldCode) {
           _hunt.clues[pointingClue.code] = pointingClue.copyWith(nextClueCode: newCode);
         }
         // Handle decisionNextClueCodes update
         if (pointingClue.decisionNextClueCodes?.contains(oldCode) ?? false) {
            final newDecisionCodes = pointingClue.decisionNextClueCodes!
                .map((code) => code == oldCode ? newCode : code)
                .toList();
            _hunt.clues[pointingClue.code] = pointingClue.copyWith(decisionNextClueCodes: newDecisionCodes);
         }
      }
    }

    // 4. Add/update the clue with the new data
    _hunt.clues[newCode] = updatedClue;
    saveChanges();
    notifyListeners();
  }

  /// Assigns real-world GPS coordinates to a station.
  void assignGpsToStation(String code, double latitude, double longitude) {
    final clue = _hunt.clues[code];
    if (clue == null) return;
  
    _hunt.clues[code] = clue.copyWith(latitude: latitude, longitude: longitude);
    saveChanges();
    notifyListeners();
  }

  /// Inserts a new station after a target station in the order.
  void insertStationAfter(String targetCode, String newStationCode) {
    final targetClue = _hunt.clues[targetCode];
    final newClue = _hunt.clues[newStationCode];
    if (targetClue == null || newClue == null) return;

    final successorCode = targetClue.nextClueCode;

    _hunt.clues[targetCode] = targetClue.copyWith(nextClueCode: newStationCode);
    _hunt.clues[newStationCode] = newClue.copyWith(nextClueCode: successorCode);
    final targetIndex = _hunt.clueOrder.indexOf(targetCode);
    _hunt.clueOrder.insert(targetIndex + 1, newStationCode);

    saveChanges();
    notifyListeners();
  }
  
  /// Inserts a new station before a target station in the order.
  void insertStationBefore(String targetCode, String newStationCode) {
    final newClue = _hunt.clues[newStationCode];
    if (newClue == null) return;

    final predecessor = _hunt.clues.values.firstWhere(
      (c) => c.nextClueCode == targetCode,
      orElse: () => Clue(code: '', type: 'text', content: ''),
    );

    if (predecessor.code.isNotEmpty) {
      _hunt.clues[predecessor.code] = predecessor.copyWith(nextClueCode: newStationCode);
    }
    _hunt.clues[newStationCode] = newClue.copyWith(nextClueCode: targetCode);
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
    String? newArchetype,
    String? newAgeGroup,
    String? newAiSystemPrompt,
    List<String>? newSelectedModifiers,
    String? newAiLanguage,
    String? newThemeId,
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
      archetype: newArchetype ?? _hunt.archetype,
      ageGroup: newAgeGroup ?? _hunt.ageGroup,
      aiSystemPrompt: newAiSystemPrompt ?? _hunt.aiSystemPrompt,
      selectedModifiers: newSelectedModifiers ?? _hunt.selectedModifiers,
      aiLanguage: newAiLanguage ?? _hunt.aiLanguage,
      themeId: newThemeId ?? _hunt.themeId,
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

  Future<void> updateAllowRiddleSkips(bool allowSkips) async {
    await updateHuntSettings(
      _hunt.name,
      _hunt.briefingText,
      _hunt.briefingImageUrl,
      _hunt.targetTimeInMinutes,
      allowSkips,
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

  /// Updates the hunt's items and starting item IDs and saves changes.
  Future<void> updateHuntItems(Map<String, Item> newItems, List<String> newStartingItemIds) async {
    _hunt = Hunt(
      name: _hunt.name,
      clues: _hunt.clues,
      briefingText: _hunt.briefingText,
      briefingImageUrl: _hunt.briefingImageUrl,
      targetTimeInMinutes: _hunt.targetTimeInMinutes,
      items: newItems,
      startingItemIds: newStartingItemIds,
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
      aiLanguage: _hunt.aiLanguage,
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

