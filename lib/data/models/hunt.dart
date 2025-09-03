// lib/data/models/hunt.dart

import 'clue.dart';
import 'item.dart';

/// Repräsentiert einen Geofence-Auslöser.
///
/// Ein Geofence ist ein virtueller geografischer Bereich. Dieser Auslöser wird
/// aktiv, wenn der Spieler diesen Bereich betritt, und kann eine Nachricht anzeigen,
/// Belohnungen vergeben oder Medien abspielen.
class GeofenceTrigger {
  /// Eine eindeutige ID für den Auslöser.
  final String id;
  /// Der Breitengrad des Mittelpunkts des Geofence.
  final double latitude;
  /// Der Längengrad des Mittelpunkts des Geofence.
  final double longitude;
  /// Der Radius des Geofence in Metern.
  final double radius;
  /// Die Nachricht, die angezeigt wird, wenn der Auslöser aktiviert wird.
  final String message;
  /// Die ID des Items, das als Belohnung vergeben wird.
  final String? rewardItemId;
  /// Der Code des Hinweises, der als Belohnung freigeschaltet wird.
  final String? rewardClueCode;
  /// Gibt an, ob dieser Auslöser bereits aktiviert wurde.
  bool hasBeenTriggered;
  /// Der Typ der Medien, die abgespielt werden sollen (z.B. 'audio', 'video').
  final String? mediaType;
  /// Der Pfad zum Inhalt der Medien.
  final String? mediaContentPath;
  /// Gibt an, ob die Medien automatisch abgespielt werden sollen.
  final bool autoPlayMedia;
  /// Ein optionaler Text, der dem Notizbuch hinzugefügt wird, wenn der Auslöser aktiviert wird.
  final String? notebookEntry;

  /// Erstellt eine Instanz von [GeofenceTrigger].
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
    this.notebookEntry,
  });

  /// Erstellt eine [GeofenceTrigger]-Instanz aus einer JSON-Map.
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
      notebookEntry: json['notebookEntry'],
    );
  }

  /// Konvertiert die [GeofenceTrigger]-Instanz in eine JSON-Map.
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
      if (notebookEntry != null) 'notebookEntry': notebookEntry,
    };
  }
}


/// Repräsentiert eine komplette Schnitzeljagd.
///
/// Diese Klasse ist das Hauptdatenmodell für eine Jagd und enthält alle
/// zugehörigen Informationen, wie Hinweise, Items, Einstellungen und Metadaten.
class Hunt {
  /// Der interne, eindeutige Name der Jagd.
  final String name;
  /// Der Anzeigename der Jagd, der in der UI angezeigt wird.
  final String? displayName;
  /// Eine Map von Hinweisen, die zu dieser Jagd gehören, mit dem Hinweis-Code als Schlüssel.
  Map<String, Clue> clues;
  /// Der Einführungstext, der den Spielern zu Beginn der Jagd angezeigt wird.
  final String? briefingText;
  /// Der Pfad zu einem optionalen Bild, das im Briefing angezeigt wird.
  final String? briefingImageUrl;
  /// Ein optionaler Pfad zu einem Hintergrundbild.
  final String? flavorBackgroundImagePath;
  /// Die geschätzte Dauer der Jagd in Minuten.
  final int? targetTimeInMinutes;
  /// Der Pfad zu einer optionalen Audiodatei für das Briefing.
  final String? briefingAudioContentPath;
  /// Gibt an, ob die Briefing-Audiodatei in einer Schleife abgespielt werden soll.
  final bool briefingAudioLoop;
  /// Die Lautstärke der Briefing-Audiodatei.
  final double briefingAudioVolume;
  /// Eine Map von Items, die in dieser Jagd verfügbar sind.
  Map<String, Item> items;
  /// Eine Liste von Item-IDs, die der Spieler zu Beginn der Jagd erhält.
  final List<String> startingItemIds;
  /// Eine Liste von Geofence-Auslösern für diese Jagd.
  final List<GeofenceTrigger> geofenceTriggers;
  /// Die festgelegte Reihenfolge der Hinweise.
  final List<String> clueOrder;
  /// Die primäre Farbe für das Theme dieser Jagd als Hex-String.
  final String? primaryColorHex;
  /// Die Schriftfamilie für das Theme dieser Jagd.
  final String? fontFamily;
  /// Die ID des Themes, das für diese Jagd verwendet werden soll.
  final String? themeId;

  /// Gibt an, ob Hinweise aktiviert sind.
  final bool hintsEnabled;
  /// Die Verzögerung in Sekunden, nach der ein Hinweis verfügbar wird.
  final int hintDelayInSeconds;
  /// Gibt an, ob für die Inanspruchnahme eines Hinweises Punkte abgezogen werden.
  final bool hintDeductsPoints;
  /// Der prozentuale Punktabzug für einen Hinweis.
  final int hintPointDeduction;

  /// Gibt an, ob Rätsel übersprungen werden dürfen.
  final bool allowRiddleSkips;
  /// Gibt an, ob das Spieler-Dashboard angezeigt werden soll.
  final bool showDashboard;
  /// Der KI-Archetyp, der für diese Jagd verwendet wird.
  final String? archetype;
  /// Die Ziel-Altersgruppe für die KI-generierten Inhalte.
  final String? ageGroup;
  /// Ein benutzerdefinierter System-Prompt für die KI.
  final String? aiSystemPrompt;
  /// Eine Liste von ausgewählten Stil-Modifikatoren für die KI.
  final List<String>? selectedModifiers;
  /// Die Sprache, in der die KI antworten soll.
  final String? aiLanguage;

  /// Erstellt eine Instanz von [Hunt].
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
    this.themeId,
    this.hintsEnabled = true,
    this.hintDelayInSeconds = 90,
    this.hintDeductsPoints = true,
    this.hintPointDeduction = 5,
    this.allowRiddleSkips = false,
    this.showDashboard = false,
    this.archetype,
    this.ageGroup,
    this.aiSystemPrompt,
    this.selectedModifiers,
    this.aiLanguage,
  })  : clues = clues ?? {},
        items = items ?? {},
        startingItemIds = startingItemIds ?? [],
        geofenceTriggers = geofenceTriggers ?? [],
        clueOrder = clueOrder ?? [];

  /// Erstellt eine [Hunt]-Instanz aus einer JSON-Map.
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
      themeId: json['themeId'] as String?,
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
          : null,
      aiLanguage: json['aiLanguage'] as String?,
    );
  }

  /// Konvertiert die [Hunt]-Instanz in eine JSON-Map.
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
      'themeId': themeId,
      'hintsEnabled': hintsEnabled,
      'hintDelayInSeconds': hintDelayInSeconds,
      'hintDeductsPoints': hintDeductsPoints,
      'hintPointDeduction': hintPointDeduction,
      'allowRiddleSkips': allowRiddleSkips,
      'showDashboard': showDashboard,
      if (archetype != null) 'archetype': archetype,
      if (ageGroup != null) 'ageGroup': ageGroup,
      if (aiSystemPrompt != null) 'aiSystemPrompt': aiSystemPrompt,
      if (selectedModifiers != null) 'selectedModifiers': selectedModifiers,
      if (aiLanguage != null) 'aiLanguage': aiLanguage,
    };
  }
}
