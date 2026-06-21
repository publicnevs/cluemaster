// lib/features/admin/state/hunt_provider.dart

import 'package:clue_master/data/models/library_component.dart';
import 'package:flutter/foundation.dart';
import 'command_history.dart';
import 'commands.dart';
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
  final CommandHistory commandHistory = CommandHistory();

  late Hunt _hunt;
  Hunt get hunt => _hunt;

  Set<String> _deadEndCodes = {};
  Set<String> get deadEndCodes => _deadEndCodes;

  Set<String> _unreachableCodes = {};
  Set<String> get unreachableCodes => _unreachableCodes;

  /// Loads a hunt into the provider and performs initial validation.
  void loadHunt(Hunt hunt) {
    _hunt = hunt;
    // Stellt sicher, dass der Provider auf Änderungen in der History lauscht,
    // um z.B. UI-Buttons (Undo/Redo) zu aktualisieren.
    commandHistory.addListener(notifyListeners);
    // Setzt den Verlauf zurück, wenn eine neue Mission geladen wird.
    commandHistory.clear();
    ensureClueOrder();
    validateStations();
  }

  // Methoden, um die Aktionen aus der UI an den CommandHistory weiterzuleiten
  void undo() => commandHistory.undo();
  void redo() => commandHistory.redo();

  @override
  void dispose() {
    commandHistory.removeListener(notifyListeners);
    commandHistory.dispose();
    super.dispose();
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

  // --- KORREKTUR: Fehlende Logik zum Hinzufügen/Aktualisieren von Items ---

  /// Fügt ein neues Item zur Mission hinzu.
  void addItem(Item newItem) {
    _hunt.items[newItem.id] = newItem;
    saveChanges();
    notifyListeners(); // Benachrichtigt die UI, damit die Liste aktualisiert wird.
  }

  /// Aktualisiert ein bestehendes Item. Wenn die ID geändert wurde, werden
  /// alle Referenzen in der Mission (Belohnungen, Bedingungen etc.) ebenfalls aktualisiert.
  void updateItem(String oldId, Item newItem) {
    // Entferne das alte Item aus der Map
    _hunt.items.remove(oldId);
    
    // Wenn sich die ID geändert hat, müssen alle Referenzen darauf aktualisiert werden.
    if (oldId != newItem.id) {
      _updateItemReferences(oldId: oldId, newId: newItem.id);
    }
    
    // Füge das neue oder aktualisierte Item zur Map hinzu.
    _hunt.items[newItem.id] = newItem;
    saveChanges(); // Speichert die Änderungen und benachrichtigt die UI.
  }

  /// Kombinierte Methode, die vom ItemEditor aufgerufen wird.
  /// Sie entscheidet, ob ein Item neu hinzugefügt oder ein bestehendes aktualisiert werden soll.
  void updateOrAddItem(Item? existingItem, Item newItem) {
    if (existingItem != null) {
      updateItem(existingItem.id, newItem);
    } else {
      addItem(newItem);
    }
  }

  /// Eine private Hilfsfunktion, um alle Vorkommen einer alten Item-ID
  /// durch eine neue zu ersetzen. Das ist entscheidend für die Datenkonsistenz.
  void _updateItemReferences({required String oldId, required String newId}) {
    // Start-Items aktualisieren
    if (_hunt.startingItemIds.contains(oldId)) {
      final index = _hunt.startingItemIds.indexOf(oldId);
      _hunt.startingItemIds[index] = newId;
    }

    // Alle Stationen durchgehen und Referenzen aktualisieren
    _hunt.clues.forEach((code, clue) {
      bool hasChanged = false;
      var newClue = clue;

      // Benötigtes Item
      if (newClue.requiredItemId == oldId) {
        newClue = newClue.copyWith(requiredItemId: newId);
        hasChanged = true;
      }
      // Belohnungen
      final newRewards = newClue.rewards.map((r) {
        if (r.itemId == oldId) {
          hasChanged = true;
          return Reward(itemId: newId, quantity: r.quantity, rewardType: r.rewardType);
        }
        return r;
      }).toList();
      // Zu entfernende Items
      final newItemsToRemove = newClue.itemsToRemove.map((id) => id == oldId ? newId : id).toList();
      if(newItemsToRemove.length != newClue.itemsToRemove.length) hasChanged = true;

      // Item-Interaktionen
      final newInteractions = newClue.itemInteractions.map((i) {
        if (i.itemId == oldId) {
          hasChanged = true;
          return ItemInteraction(
            itemId: newId,
            successContent: i.successContent,
            successContentType: i.successContentType,
            successDescription: i.successDescription,
            failureMessage: i.failureMessage,
            hasBeenUsed: i.hasBeenUsed,
          );
        }
        return i;
      }).toList();

      if (hasChanged) {
        _hunt.clues[code] = newClue.copyWith(
          rewards: newRewards,
          itemsToRemove: newItemsToRemove,
          itemInteractions: newInteractions,
        );
      }
    });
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

  /// Updates only the next clue code for a specific clue.
  void updateNextClueCode(String clueCode, String? nextClueCode) {
    if (_hunt.clues.containsKey(clueCode)) {
      _hunt.clues[clueCode] = _hunt.clues[clueCode]!.copyWith(nextClueCode: nextClueCode);
      saveChanges();
      notifyListeners(); // Notify to rebuild the flowchart painter
    }
  }

  /// Updates a full clue using the Command pattern for undo/redo.
  void updateClue(String oldCode, Clue updatedClue) {
    // Die eigentliche Logik wird jetzt in ein Command-Objekt gekapselt.
    // Der HuntProvider delegiert die Ausführung an den CommandHistory-Manager.
    final oldClue = _hunt.clues[oldCode];
    if (oldClue == null) {
      debugPrint("Undo/Redo Fehler: Konnte die Original-Station nicht finden.");
      return;
    }

    // Erstelle den Befehl mit dem Vorher- und Nachher-Zustand.
    final command = UpdateClueCommand(this, oldCode, oldClue, updatedClue);
    commandHistory.execute(command);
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
    String name,
    String? displayName,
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
      name: name,
      displayName: displayName,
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
      _hunt.displayName,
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
      _hunt.displayName,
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
      displayName: _hunt.displayName,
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
    String displayNameInput, {
    required String archetype,
    required String ageGroup,
    required int numberOfStations,
    List<String>? selectedModifiers,
    String? aiLanguage,
    List<String>? existingCodes,
  }) async {
    String internalName = displayNameInput
        .toLowerCase()
        .replaceAll('ä', 'ae')
        .replaceAll('ö', 'oe')
        .replaceAll('ü', 'ue')
        .replaceAll('ß', 'ss')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');

    if (internalName.isEmpty) {
      internalName = 'mission_${DateTime.now().millisecondsSinceEpoch}';
    }

    final allHunts = await _huntRepository.loadHunts();
    String finalInternalName = internalName;
    int counter = 1;
    while(allHunts.any((hunt) => hunt.name == finalInternalName)) {
      finalInternalName = '${internalName}_${counter++}';
    }

    final aiSystemPrompt = AiPromptLibrary.generateSystemPrompt(
      archetype: archetype,
      ageGroup: ageGroup,
      selectedModifiers: selectedModifiers,
    );

    final Map<String, Clue> clues = {};
    final List<String> clueOrder = [];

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
      name: finalInternalName,
      displayName: displayNameInput,
      archetype: archetype,
      ageGroup: ageGroup,
      aiSystemPrompt: aiSystemPrompt,
      selectedModifiers: selectedModifiers,
      aiLanguage: aiLanguage,
      targetTimeInMinutes: 15,
      clues: clues,
      clueOrder: clueOrder,
    );
    
    allHunts.add(newHunt);
    await _huntRepository.saveHunts(allHunts);
    return newHunt;
  }

  Future<void> updateHuntItems(Map<String, Item> newItems, List<String> newStartingItemIds) async {
    _hunt = Hunt(
      name: _hunt.name,
      displayName: _hunt.displayName,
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

  /// Checks for item dependencies required by a library component.
  /// Returns a list of missing item IDs.
  List<String> checkForDependencies(LibraryComponent component) {
    if (component.data == null) return [];

    final requiredItemIds = <String>{};
    final Map<String, dynamic> data = component.data!;

    // Extract item IDs from various possible fields
    if (data['requiredItemId'] is String) {
      requiredItemIds.add(data['requiredItemId']);
    }
    if (data['rewards'] is List) {
      for (var reward in data['rewards']) {
        if (reward is Map && reward['itemId'] is String) {
          requiredItemIds.add(reward['itemId']);
        }
      }
    }
    if (data['itemInteractions'] is List) {
      for (var interaction in data['itemInteractions']) {
        if (interaction is Map && interaction['itemId'] is String) {
          requiredItemIds.add(interaction['itemId']);
        }
      }
    }

    final existingItemIds = _hunt.items.keys.toSet();
    return requiredItemIds.difference(existingItemIds).toList();
  }

  // NEUE FUNKTION ZUM IMPORTIEREN VON KOMPONENTEN
  Future<void> importComponent(LibraryComponent component) async {
    // KORREKTUR: Null-Check für component.data hinzufügen
    if (component.data == null) {
      debugPrint("Import abgebrochen: Komponente hat keine Daten.");
      return;
    }

    switch (component.type) {
      case LibraryComponentType.station:
        final newCode = CodeGeneratorService.generateUniqueCode(_hunt.clues.keys.toList());
        // KORREKTUR: Non-null assertion (!) verwenden, da wir oben geprüft haben.
        final clue = Clue.fromJson(newCode, component.data!);
        _hunt.clues[newCode] = clue;
        _hunt.clueOrder.add(newCode);
        debugPrint("Station ${component.displayName} als $newCode importiert.");
        break;
      case LibraryComponentType.geofence:
        final newId = CodeGeneratorService.generateUniqueCode(_hunt.geofenceTriggers.map((t) => t.id).toList());
        final triggerData = Map<String, dynamic>.from(component.data!);
        triggerData['id'] = newId;
        final trigger = GeofenceTrigger.fromJson(triggerData);
        _hunt.geofenceTriggers.add(trigger);
        debugPrint("Geofence ${component.displayName} als $newId importiert.");
        break;
      case LibraryComponentType.item:
        final newId = CodeGeneratorService.generateUniqueCode(_hunt.items.keys.toList());
        final itemData = Map<String, dynamic>.from(component.data!);
        itemData['id'] = newId;
        final item = Item.fromJson(itemData);
        _hunt.items[newId] = item;
        debugPrint("Item ${component.displayName} als $newId importiert.");
        break;
      default:
        debugPrint("Unbekannter Komponententyp kann nicht importiert werden.");
        return;
    }
    await saveChanges();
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

