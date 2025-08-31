// lib/data/models/hunt.dart

import 'clue.dart';
import 'item.dart';

class GeofenceTrigger {
  final String id;
  final double latitude;
  final double longitude;
  final double radius;
  final String message;
  final String? rewardItemId;
  final String? rewardClueCode;
  bool hasBeenTriggered;
  final String? mediaType;
  final String? mediaContentPath;
  final bool autoPlayMedia;
  final String? notebookEntry; // NEU

  GeofenceTrigger({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.message,
    this.rewardItemId,
    this.rewardClueCode,
    this.hasBeenTriggered = false,
    this.mediaType,
    this.mediaContentPath,
    this.autoPlayMedia = false,
    this.notebookEntry, // NEU
  });

  factory GeofenceTrigger.fromJson(Map<String, dynamic> json) {
  return GeofenceTrigger(
      id: json['id'],
      latitude: json['latitude'],    
      longitude: json['longitude'], 
      radius: json['radius'],
      message: json['message'],
      rewardItemId: json['rewardItemId'],
      rewardClueCode: json['rewardClueCode'],
      hasBeenTriggered: json['hasBeenTriggered'] ?? false,
      mediaType: json['mediaType'],
      mediaContentPath: json['mediaContentPath'],
      autoPlayMedia: json['autoPlayMedia'] ?? false,
      notebookEntry: json['notebookEntry'], // NEU
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'message': message,
      if (rewardItemId != null) 'rewardItemId': rewardItemId,
      if (rewardClueCode != null) 'rewardClueCode': rewardClueCode,
      'hasBeenTriggered': hasBeenTriggered,
      if (mediaType != null) 'mediaType': mediaType,
      if (mediaContentPath != null) 'mediaContentPath': mediaContentPath,
      'autoPlayMedia': autoPlayMedia,
      if (notebookEntry != null) 'notebookEntry': notebookEntry, // NEU
    };
  }
}


class Hunt {
  final String name;
  final String? displayName;
  Map<String, Clue> clues;
  final String? briefingText;
  final String? briefingImageUrl;
  final String? flavorBackgroundImagePath;
  final int? targetTimeInMinutes;
  final String? briefingAudioContentPath;
  final bool briefingAudioLoop;
  final double briefingAudioVolume;
  Map<String, Item> items;
  final List<String> startingItemIds;
  final List<GeofenceTrigger> geofenceTriggers;
  final List<String> clueOrder;
  final String? primaryColorHex;
  final String? fontFamily;
  final String? themeId; // New field

  final bool hintsEnabled;
  final int hintDelayInSeconds;
  final bool hintDeductsPoints;
  final int hintPointDeduction; // z.B. 5 für 5%

  final bool allowRiddleSkips;
  final bool showDashboard;
  final String? archetype;
  final String? ageGroup;
  final String? aiSystemPrompt;
  final List<String>? selectedModifiers; // New field
  final String? aiLanguage; // New field

  Hunt({
    required this.name,
    this.displayName,
    this.briefingText,
    this.briefingImageUrl,
    this.flavorBackgroundImagePath,
    this.targetTimeInMinutes,
    this.briefingAudioContentPath,
    this.briefingAudioLoop = false,
    this.briefingAudioVolume = 1.0,
    Map<String, Clue>? clues,
    Map<String, Item>? items,
    List<String>? startingItemIds,
    List<GeofenceTrigger>? geofenceTriggers,
    List<String>? clueOrder,
    this.primaryColorHex,
    this.fontFamily,
    this.themeId, // New field in constructor
    this.hintsEnabled = true, // Standardmäßig an
    this.hintDelayInSeconds = 90, // Standard 90s
    this.hintDeductsPoints = true, // Standardmäßig an
    this.hintPointDeduction = 5, // Standard 5%
    this.allowRiddleSkips = false,
    this.showDashboard = false,
    this.archetype,
    this.ageGroup,
    this.aiSystemPrompt,
    this.selectedModifiers, // New field in constructor
    this.aiLanguage, // New field in constructor
  })  : clues = clues ?? {},
        items = items ?? {},
        startingItemIds = startingItemIds ?? [],
        geofenceTriggers = geofenceTriggers ?? [],
        clueOrder = clueOrder ?? [];

  factory Hunt.fromJson(Map<String, dynamic> json) {
    final cluesData = json['clues'] as Map<String, dynamic>;
    final cluesMap = cluesData.map(
      (code, clueJson) => MapEntry(code, Clue.fromJson(code, clueJson)),
    );

    final itemsData = json['items'] as Map<String, dynamic>? ?? {};
    final itemsMap = itemsData.map(
      (id, itemJson) => MapEntry(id, Item.fromJson(itemJson..['id'] = id)),
    );


    return Hunt(
      name: json['name'],
      displayName: json['displayName'] as String?,
      clues: cluesMap,
      briefingText: json['briefingText'] as String?,
      briefingImageUrl: json['briefingImageUrl'] as String?,
      flavorBackgroundImagePath: json['flavorBackgroundImagePath'] as String?,
      targetTimeInMinutes: json['targetTimeInMinutes'] as int?,
      briefingAudioContentPath: json['briefingAudioContentPath'] as String?,
      briefingAudioLoop: json['briefingAudioLoop'] ?? false,
      briefingAudioVolume: (json['briefingAudioVolume'] as num?)?.toDouble() ?? 1.0,
      items: itemsMap,
      startingItemIds: json['startingItemIds'] != null
          ? List<String>.from(json['startingItemIds'])
          : [],
      geofenceTriggers: json['geofenceTriggers'] != null
          ? (json['geofenceTriggers'] as List)
              .map((triggerJson) => GeofenceTrigger.fromJson(triggerJson))
              .toList()
          : [],
      clueOrder: json['clueOrder'] != null
          ? List<String>.from(json['clueOrder'])
          : [],
      primaryColorHex: json['primaryColorHex'],
      fontFamily: json['fontFamily'],
      themeId: json['themeId'] as String?, // New field fromJson
      hintsEnabled: json['hintsEnabled'] ?? true,
      hintDelayInSeconds: json['hintDelayInSeconds'] ?? 90,
      hintDeductsPoints: json['hintDeductsPoints'] ?? true,
      hintPointDeduction: json['hintPointDeduction'] ?? 5,
      allowRiddleSkips: json['allowRiddleSkips'] ?? false,
      showDashboard: json['showDashboard'] ?? false,
      archetype: json['archetype'] as String?,
      ageGroup: json['ageGroup'] as String?,
      aiSystemPrompt: json['aiSystemPrompt'] as String?,
      selectedModifiers: json['selectedModifiers'] != null
          ? List<String>.from(json['selectedModifiers'])
          : null, // New field fromJson
      aiLanguage: json['aiLanguage'] as String?, // New field fromJson
    );
  }

  Map<String, dynamic> toJson() {
    final cluesJson = clues.map(
      (code, clue) => MapEntry(code, clue.toJson()),
    );
    
    final itemsJson = items.map(
      (id, item) => MapEntry(id, item.toJson()),
    );

    final geofenceTriggersJson =
        geofenceTriggers.map((trigger) => trigger.toJson()).toList();


    return {
      'name': name,
      if (displayName != null) 'displayName': displayName,
      'briefingText': briefingText,
      'briefingImageUrl': briefingImageUrl,
      if (flavorBackgroundImagePath != null) 'flavorBackgroundImagePath': flavorBackgroundImagePath,
      if (targetTimeInMinutes != null) 'targetTimeInMinutes': targetTimeInMinutes,
      if (briefingAudioContentPath != null) 'briefingAudioContentPath': briefingAudioContentPath,
      'briefingAudioLoop': briefingAudioLoop,
      'briefingAudioVolume': briefingAudioVolume,
      'items': itemsJson,
      'startingItemIds': startingItemIds,
      'geofenceTriggers': geofenceTriggersJson,
      'clues': cluesJson,
      'clueOrder': clueOrder,
      'primaryColorHex': primaryColorHex,
      'fontFamily': fontFamily,
      'themeId': themeId, // New field toJson
      'hintsEnabled': hintsEnabled,
      'hintDelayInSeconds': hintDelayInSeconds,
      'hintDeductsPoints': hintDeductsPoints,
      'hintPointDeduction': hintPointDeduction,
      'allowRiddleSkips': allowRiddleSkips,
      'showDashboard': showDashboard,
      if (archetype != null) 'archetype': archetype,
      if (ageGroup != null) 'ageGroup': ageGroup,
      if (aiSystemPrompt != null) 'aiSystemPrompt': aiSystemPrompt,
      if (selectedModifiers != null) 'selectedModifiers': selectedModifiers, // New field toJson
      if (aiLanguage != null) 'aiLanguage': aiLanguage, // New field toJson
    };
  }
}
