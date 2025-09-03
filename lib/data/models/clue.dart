// lib/data/models/clue.dart

/// Repräsentiert einen einzelnen Schritt in einer Wegbeschreibung.
///
/// Wird für Rätsel vom Typ [RiddleType.pathDirection] verwendet.
class PathStep {
  /// Die Himmelsrichtung für diesen Schritt (z.B. "Nord", "Südost").
  final String direction;
  /// Die Distanz für diesen Schritt in Metern.
  final int distance;

  /// Erstellt eine Instanz von [PathStep].
  PathStep({required this.direction, required this.distance});

  /// Erstellt eine [PathStep]-Instanz aus einer JSON-Map.
  factory PathStep.fromJson(Map<String, dynamic> json) {
    return PathStep(
      direction: json['direction'],
      distance: json['distance'],
    );
  }

  /// Konvertiert die [PathStep]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'direction': direction,
      'distance': distance,
    };
  }
}


/// Definiert eine "Wenn-Dann"-Regel für die Interaktion mit einem Inventar-Item an einer Station.
class ItemInteraction {
  /// Die ID des Items, das diese Interaktion auslöst.
  final String itemId;
  /// Der neue Inhalt (Text oder Bildpfad), der nach erfolgreicher Interaktion angezeigt wird.
  final String successContent;
  /// Der Typ des neuen Inhalts ('image' oder 'text').
  final String successContentType;
  /// Ein optionaler neuer Beschreibungstext für die Station.
  final String? successDescription;
  /// Eine optionale Nachricht, die angezeigt wird, wenn ein falsches Item verwendet wird.
  final String? failureMessage;
  /// Speichert, ob diese Interaktion bereits ausgelöst wurde.
  bool hasBeenUsed;

  /// Erstellt eine Instanz von [ItemInteraction].
  ItemInteraction({
    required this.itemId,
    required this.successContent,
    required this.successContentType,
    this.successDescription,
    this.failureMessage,
    this.hasBeenUsed = false,
  });

    /// Erstellt eine [ItemInteraction]-Instanz aus einer JSON-Map.
  factory ItemInteraction.fromJson(Map<String, dynamic> json) {
    return ItemInteraction(
      itemId: json['itemId'],
      successContent: json['successContent'],
      successContentType: json['successContentType'],
      successDescription: json['successDescription'],
      failureMessage: json['failureMessage'],
      hasBeenUsed: json['hasBeenUsed'] ?? false,
    );
  }

  /// Konvertiert die [ItemInteraction]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'successContent': successContent,
      'successContentType': successContentType,
      'successDescription': successDescription,
      'failureMessage': failureMessage,
      'hasBeenUsed': hasBeenUsed,
    };
  }
}

/// Definiert die verschiedenen Arten von Rätseln, die eine Station haben kann.
enum RiddleType {
  /// Kein Rätsel vorhanden.
  none,
  /// Ein einfaches Text-Antwort-Rätsel.
  text,
  /// Ein Multiple-Choice-Rätsel.
  multipleChoice,
  /// Ein GPS-basiertes Rätsel, bei dem ein bestimmter Ort erreicht werden muss.
  gps,
  /// Eine Entscheidungsfrage mit mehreren Ausgängen.
  decision,
  /// Ein Rätsel, das auf einer Wegbeschreibung basiert.
  pathDirection,
  /// Ein allgemeiner Rätseltyp.
  riddle,
  /// Löst aus, wenn ein GPS-Geofence betreten wird.
  gpsTrigger,
}

/// Definiert visuelle Effekte, die auf Bilder angewendet werden können.
enum ImageEffect {
  /// Kein Effekt.
  none,
  /// Invertiert die Farben des Bildes.
  invertColors,
  /// Wandelt das Bild in Schwarz-Weiß um.
  blackAndWhite,
  /// Zeitgesteuerter Effekt.
  timeTrigger,
  /// Verpixelt das Bild.
  mosaic,
  /// Teilt das Bild in Puzzleteile.
  puzzle,
  /// Wendet einen Polaroid-Effekt an.
  polaroid,
}

/// Definiert visuelle Effekte, die auf Texte angewendet werden können.
enum TextEffect {
  /// Kein Effekt.
  none,
  /// Wandelt den Text in Morsecode um.
  morseCode,
  /// Kehrt den Text um.
  reverse,
  /// Entfernt alle Vokale aus dem Text.
  noVowels,
  /// Spiegelt jedes Wort im Text.
  mirrorWords,
}

/// Definiert, wann eine Belohnung vergeben wird.
enum RewardType {
  /// Automatisch beim Betreten der Station.
  auto,
  /// Alle Belohnungen auf einmal nach dem Lösen des Rätsels.
  all,
}

/// Definiert, wann ein Notizbucheintrag erstellt wird.
enum NotebookTrigger {
  /// Beim Betreten der Station.
  onEntry,
  /// Nach dem Lösen des Rätsels (Standard).
  onSolve,
}

/// Definiert die Art des Übergangs zur nächsten Station.
enum TransitionType {
  /// Der Spieler muss den nächsten Code manuell eingeben.
  manual,
  /// Der nächste Code wird automatisch animiert eingetippt.
  animatedInput,
  /// Die nächste Station wird direkt geladen, ohne das Codeschloss zu zeigen.
  directJump,
  /// Nach Erreichen eines Geofence-Ziels wird der Code animiert eingetippt.
  geoAnimatedInput,
  /// Nach Erreichen eines Geofence-Ziels wird direkt zur nächsten Station gesprungen.
  geoDirectJump,
}

/// Repräsentiert eine Belohnung, die ein Spieler erhalten kann.
class Reward {
  /// Die ID des Items, das als Belohnung vergeben wird.
  final String itemId;
  /// Die Anzahl der Items, die vergeben werden.
  final int quantity;
  /// Der Typ der Belohnung, der bestimmt, wann sie vergeben wird.
  final RewardType rewardType;

  /// Erstellt eine Instanz von [Reward].
  Reward({required this.itemId, this.quantity = 1, this.rewardType = RewardType.all});

  /// Erstellt eine [Reward]-Instanz aus einer JSON-Map.
  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      itemId: json['itemId'],
      quantity: json['quantity'] ?? 1,
      rewardType: RewardType.values.firstWhere(
          (e) => e.toString() == json['rewardType'],
          orElse: () => RewardType.all),
    );
  }

  /// Konvertiert die [Reward]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'quantity': quantity,
      'rewardType': rewardType.toString(),
    };
  }
}

/// Repräsentiert Hilfestellungen für ein Rätsel.
class Help {
  /// Der erste Hinweis.
  final String? hint1;
  /// Der zweite Hinweis.
  final String? hint2;
  /// Die direkte Lösung des Rätsels.
  final String? solution;

  /// Erstellt eine Instanz von [Help].
  const Help({this.hint1, this.hint2, this.solution});

  /// Erstellt eine [Help]-Instanz aus einer JSON-Map.
  factory Help.fromJson(Map<String, dynamic> json) {
    return Help(
      hint1: json['hint1'],
      hint2: json['hint2'],
      solution: json['solution'],
    );
  }

  /// Konvertiert die [Help]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      if (hint1 != null) 'hint1': hint1,
      if (hint2 != null) 'hint2': hint2,
      if (solution != null) 'solution': solution,
    };
  }

  /// Erstellt eine Kopie dieser [Help]-Instanz mit den angegebenen Änderungen.
  Help copyWith({
    String? hint1,
    String? hint2,
    String? solution,
  }) {
    return Help(
      hint1: hint1 ?? this.hint1,
      hint2: hint2 ?? this.hint2,
      solution: solution ?? this.solution,
    );
  }

  /// Gibt `true` zurück, wenn mindestens ein Hinweis oder eine Lösung vorhanden ist.
  bool get hasHints => hint1 != null || hint2 != null || solution != null;
}

/// Repräsentiert einen Reiz (Stimulus), der dem Spieler präsentiert wird.
class Stimulus {
  /// Der Typ des Reizes (z.B. 'text', 'image').
  final String type;
  /// Der Inhalt des Reizes (z.B. der Text oder der Bildpfad).
  final String content;
  /// Eine optionale Beschreibung des Reizes.
  final String? description;

  /// Erstellt eine Instanz von [Stimulus].
  Stimulus({required this.type, required this.content, this.description});

  /// Erstellt eine [Stimulus]-Instanz aus einer JSON-Map.
  factory Stimulus.fromJson(Map<String, dynamic> json) {
    return Stimulus(
      type: json['type'],
      content: json['content'],
      description: json['description'],
    );
  }

  /// Konvertiert die [Stimulus]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'content': content,
      if (description != null) 'description': description,
    };
  }
}

/// Repräsentiert einen geografischen Standort.
class Location {
  /// Der Breitengrad.
  final double latitude;
  /// Der Längengrad.
  final double longitude;
  /// Der Radius um den Standort in Metern.
  final double radius;

  /// Erstellt eine Instanz von [Location].
  Location({required this.latitude, required this.longitude, required this.radius});

  /// Erstellt eine [Location]-Instanz aus einer JSON-Map.
  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: json['latitude'],
      longitude: json['longitude'],
      radius: json['radius'],
    );
  }

  /// Konvertiert die [Location]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
    };
  }
}

/// Repräsentiert Optionen für Medien (Audio/Video).
class MediaOptions {
  /// Ob das Medium in einer Schleife abgespielt werden soll.
  final bool loop;
  /// Die Lautstärke des Mediums (0.0 bis 1.0).
  final double volume;
  /// Ob die Steuerelemente für das Medium ausgeblendet werden sollen.
  final bool hideControls;

  /// Erstellt eine Instanz von [MediaOptions].
  const MediaOptions({this.loop = false, this.volume = 1.0, this.hideControls = false});

  /// Erstellt eine [MediaOptions]-Instanz aus einer JSON-Map.
  factory MediaOptions.fromJson(Map<String, dynamic> json) {
    return MediaOptions(
      loop: json['loop'] ?? false,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
      hideControls: json['hideControls'] ?? false,
    );
  }

  /// Konvertiert die [MediaOptions]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'loop': loop,
      'volume': volume,
      'hideControls': hideControls,
    };
  }
}

/// Repräsentiert Optionen zum Teilen von Inhalten.
class ShareOptions {
  /// Die Methode zum Teilen (z.B. 'sms', 'whatsapp').
  final String method;
  /// Der zu teilende Text.
  final String shareText;
  /// Der Empfänger der geteilten Nachricht.
  final String? recipient;

  /// Erstellt eine Instanz von [ShareOptions].
  ShareOptions({required this.method, required this.shareText, this.recipient});

  /// Erstellt eine [ShareOptions]-Instanz aus einer JSON-Map.
  factory ShareOptions.fromJson(Map<String, dynamic> json) {
    return ShareOptions(
      method: json['method'],
      shareText: json['shareText'],
      recipient: json['recipient'],
    );
  }

  /// Konvertiert die [ShareOptions]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'shareText': shareText,
      if (recipient != null) 'recipient': recipient,
    };
  }

  /// Erstellt eine Kopie dieser [ShareOptions]-Instanz mit den angegebenen Änderungen.
  ShareOptions copyWith({
    String? method,
    String? shareText,
    String? recipient,
  }) {
    return ShareOptions(
      method: method ?? this.method,
      shareText: shareText ?? this.shareText,
      recipient: recipient ?? this.recipient,
    );
  }
}

/// Repräsentiert die Konfiguration für den "Magischen Scanner".
class MagicalScanner {
  /// Die Dauer des Scanvorgangs in Sekunden.
  final int scanTimeS;
  /// Die Empfindlichkeit der Bewegungserkennung.
  final String movementSensitivity;
  /// Die Lautstärke des Scan-Videos.
  final double videoVolume;
  /// Ob der Scan durch Tippen pausiert werden kann.
  final bool tapToPause;
  /// Das Inventar-Item, das für den Scan benötigt wird.
  final String? inventoryItem;
  /// Ein optionaler Einführungstext für den Scanner.
  final String? introText;
  /// Ein optionaler Timeout in Sekunden.
  final int? timeoutS;
  /// Ein optionaler Belohnungstext nach erfolgreichem Scan.
  final String? rewardText;

  /// Erstellt eine Instanz von [MagicalScanner].
  const MagicalScanner({
    this.scanTimeS = 10,
    this.movementSensitivity = 'medium',
    this.videoVolume = 1.0,
    this.tapToPause = true,
    this.inventoryItem,
    this.introText,
    this.timeoutS,
    this.rewardText,
  });

  /// Erstellt eine [MagicalScanner]-Instanz aus einer JSON-Map.
  factory MagicalScanner.fromJson(Map<String, dynamic> json) {
    return MagicalScanner(
      scanTimeS: json['scan_time_s'] ?? 10,
      movementSensitivity: json['movement_sensitivity'] ?? 'medium',
      videoVolume: json['video_volume'] ?? 1.0,
      tapToPause: json['tap_to_pause'] ?? true,
      inventoryItem: json['inventory_item'],
      introText: json['introText'],
      timeoutS: json['timeoutS'],
      rewardText: json['rewardText'],
    );
  }

  /// Konvertiert die [MagicalScanner]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'scan_time_s': scanTimeS,
      'movement_sensitivity': movementSensitivity,
      'video_volume': videoVolume,
      'tap_to_pause': tapToPause,
      if (inventoryItem != null) 'inventory_item': inventoryItem,
      if (introText != null) 'introText': introText,
      if (timeoutS != null) 'timeoutS': timeoutS,
      if (rewardText != null) 'rewardText': rewardText,
    };
  }

  /// Erstellt eine Kopie dieser [MagicalScanner]-Instanz mit den angegebenen Änderungen.
  MagicalScanner copyWith({
    int? scanTimeS,
    String? movementSensitivity,
    double? videoVolume,
    bool? tapToPause,
    String? inventoryItem,
    String? introText,
    int? timeoutS,
    String? rewardText,
  }) {
    return MagicalScanner(
      scanTimeS: scanTimeS ?? this.scanTimeS,
      movementSensitivity: movementSensitivity ?? this.movementSensitivity,
      videoVolume: videoVolume ?? this.videoVolume,
      tapToPause: tapToPause ?? this.tapToPause,
      inventoryItem: inventoryItem ?? this.inventoryItem,
      introText: introText ?? this.introText,
      timeoutS: timeoutS ?? this.timeoutS,
      rewardText: rewardText ?? this.rewardText,
    );
  }
}

/// Repräsentiert eine einzelne Station (einen Hinweis) in einer Schnitzeljagd.
///
/// Diese Klasse ist das zentrale Datenmodell für eine Station und enthält alle
/// Informationen, die für deren Darstellung und Interaktion benötigt werden,
/// wie z.B. Inhalt, Rätsel, Belohnungen und Übergänge.
class Clue {
  /// Der einzigartige Code, der diese Station freischaltet.
  final String code;
  /// Der Name der Station.
  final String? name;
  /// Gibt an, ob die Station gelöst wurde.
  bool solved;
  /// Gibt an, ob die Station bereits angesehen wurde.
  bool hasBeenViewed;
  /// Der Zeitstempel, wann die Station zum ersten Mal angesehen wurde.
  DateTime? viewedTimestamp;

  /// Der Typ des Hauptinhalts (z.B. 'text', 'image', 'video').
  final String type;
  /// Der Hauptinhalt der Station (Text oder Dateipfad).
  final String content;
  /// Eine optionale Beschreibung, die unter dem Hauptinhalt angezeigt wird.
  final String? description;
  /// Der Pfad zu einem optionalen Hintergrundbild.
  final String? backgroundImagePath;
  /// Ein visueller Effekt, der auf das Bild angewendet wird.
  final ImageEffect imageEffect;
  /// Ein visueller Effekt, der auf den Text angewendet wird.
  final TextEffect textEffect;
  /// Die Frage für das Rätsel dieser Station.
  final String? question;
  /// Der Typ des Rätsels.
  final RiddleType riddleType;
  /// Die Antwort auf das Rätsel.
  final String? answer;
  /// Die Antwort für ein Pinput-Rätsel (Muster).
  final String? patternAnswer;
  /// Eine Liste von Optionen für Multiple-Choice- oder Entscheidungsrätsel.
  final List<String>? options;
  /// Die Hilfestellungen für das Rätsel.
  final Help help;
  /// Der Breitengrad für GPS-basierte Rätsel.
  final double? latitude;
  /// Der Längengrad für GPS-basierte Rätsel.
  final double? radius;
  /// Ein Text, der nach dem Lösen des Rätsels als Belohnung angezeigt wird.
  final String? rewardText;
  /// Der Code der nächsten Station.
  final String? nextClueCode;
  /// Gibt an, ob dies die letzte Station der Jagd ist.
  final bool isFinalClue;
  
  /// Die Art des Übergangs zur nächsten Station.
  final TransitionType transitionType;
  /// Eine Liste von Codes für die nächsten Stationen bei einem Entscheidungsrätsel.
  final List<String>? decisionNextClueCodes;
  /// Die ID des Items, das benötigt wird, um diese Station zu lösen.
  final String? requiredItemId;
  /// Die Zeit in Sekunden, nach der ein zeitgesteuerter Trigger ausgelöst wird.
  final int? timedTriggerAfterSeconds;
  /// Die Nachricht, die beim zeitgesteuerten Trigger angezeigt wird.
  final String? timedTriggerMessage;
  /// Die ID des Items, das als Belohnung beim zeitgesteuerten Trigger vergeben wird.
  final String? timedTriggerRewardItemId;
  /// Der Code der nächsten Station, die beim zeitgesteuerten Trigger freigeschaltet wird.
  final String? timedTriggerNextClueCode;
  /// Eine Liste von Item-Interaktionen für diese Station.
  final List<ItemInteraction> itemInteractions;
  /// Eine Liste von Wegbeschreibungs-Schritten.
  final List<PathStep> pathSteps;
  /// Gibt an, ob Medien automatisch gestartet werden sollen.
  final bool autostartMedia;

  /// Eine Liste von Übergangsarten für die Ausgänge eines Entscheidungsrätsels.
  final List<TransitionType> decisionTransitions;
  /// Gibt an, ob das Rätsel übersprungen werden darf.
  final bool allowRiddleSkip;

  /// Eine Liste von Belohnungen, die bei dieser Station vergeben werden.
  final List<Reward> rewards;
  /// Eine Liste von Item-IDs, die nach dem Lösen dieser Station aus dem Inventar entfernt werden.
  final List<String> itemsToRemove;

  /// Der Reiz, der dem Spieler präsentiert wird.
  final Stimulus? stimulus;
  /// Der geografische Standort dieser Station.
  final Location? location;
  /// Optionen für Medieninhalte.
  final MediaOptions mediaOptions;

  /// Eine Beschreibung der Aufgabe für diese Station.
  final String? taskDescription;
  /// Optionen zum Teilen von Inhalten.
  final ShareOptions? shareOptions;

  /// Die Konfiguration für den "Magischen Scanner".
  final MagicalScanner? magicalScanner;
  /// Der Text, der nach dem Lösen der Station ins Notizbuch eingetragen wird.
  final String? notebookEntry;
  /// Der Auslöser für den Notizbucheintrag.
  final NotebookTrigger notebookTrigger;
  /// Der Pfad zu einer optionalen Audiodatei.
  final String? audioContentPath;
  /// Gibt an, ob die Audiodatei in einer Schleife abgespielt werden soll.
  final bool audioLoop;
  /// Die Lautstärke der Audiodatei.
  final double audioVolume;
  /// Gibt an, ob die globalen App-Sounds für diese Station deaktiviert werden sollen.
  final bool disableAppSounds;

  /// Erstellt eine Instanz von [Clue].
  Clue({
    required this.code,
    this.name,
    this.solved = false,
    this.hasBeenViewed = false,
    this.viewedTimestamp,
    required this.type,
    required this.content,
    this.description,
    this.backgroundImagePath,
    this.imageEffect = ImageEffect.none,
    this.textEffect = TextEffect.none,
    this.question,
    this.riddleType = RiddleType.none,
    this.answer,
    this.patternAnswer,
    this.options,
    this.help = const Help(),
    this.latitude,
    this.longitude,
    this.radius,
    this.rewardText,
    this.nextClueCode,
    this.isFinalClue = false,
    this.transitionType = TransitionType.animatedInput,
    this.requiredItemId,
    this.timedTriggerAfterSeconds,
    this.timedTriggerMessage,
    this.timedTriggerRewardItemId,
    this.timedTriggerNextClueCode,
    this.decisionNextClueCodes,
    this.itemInteractions = const [],
    this.pathSteps = const [],
    this.autostartMedia = false,
    List<TransitionType>? decisionTransitions,
    this.allowRiddleSkip = false,
    this.rewards = const [],
    this.itemsToRemove = const [],
    this.stimulus,
    this.location,
    this.mediaOptions = const MediaOptions(),
    this.taskDescription,
    this.shareOptions,
    this.magicalScanner,
    this.notebookEntry,
    this.notebookTrigger = NotebookTrigger.onSolve,
    this.audioContentPath,
    this.audioLoop = false,
    this.audioVolume = 1.0,
    this.disableAppSounds = false,
  }) : decisionTransitions = decisionTransitions ?? List.filled(4, TransitionType.animatedInput);

  /// Gibt `true` zurück, wenn die Station ein Rätsel ist.
  bool get isRiddle => riddleType != RiddleType.none;
  /// Gibt `true` zurück, wenn die Station ein GPS-Rätsel ist.
  bool get isGpsRiddle => isRiddle && riddleType == RiddleType.gps;
  /// Gibt `true` zurück, wenn die Station ein Multiple-Choice-Rätsel ist.
  bool get isMultipleChoice => isRiddle && riddleType == RiddleType.multipleChoice;
  /// Gibt `true` zurück, wenn die Station ein Entscheidungsrätsel ist.
  bool get isDecisionRiddle => isRiddle && riddleType == RiddleType.decision;
  /// Gibt `true` zurück, wenn die Station ein Wegbeschreibungs-Rätsel ist.
  bool get isPathDirectionRiddle => isRiddle && riddleType == RiddleType.pathDirection;

  /// Erstellt eine [Clue]-Instanz aus einer JSON-Map.
  factory Clue.fromJson(String code, Map<String, dynamic> json) {
    // Migrationslogik für TransitionType
    TransitionType transitionType;
    if (json['transitionType'] != null) {
      transitionType = TransitionType.values.firstWhere(
        (e) => e.toString() == json['transitionType'],
        orElse: () => TransitionType.animatedInput,
      );
    } else if (json['autoTriggerNextClue'] != null) {
      // Rückwärtskompatibilität für das alte 'autoTriggerNextClue'
      transitionType = json['autoTriggerNextClue'] ? TransitionType.animatedInput : TransitionType.manual;
    } else {
      transitionType = TransitionType.animatedInput; // Standardwert
    }

    // Migrationslogik für decisionTransitions
    List<TransitionType> decisionTransitions;
    if (json['decisionTransitions'] != null) {
      decisionTransitions = (json['decisionTransitions'] as List)
          .map((t) => TransitionType.values.firstWhere(
                (e) => e.toString() == t,
                orElse: () => TransitionType.animatedInput,
              ))
          .toList();
    } else if (json['decisionAutoTriggers'] != null) {
      // Rückwärtskompatibilität für 'decisionAutoTriggers'
      decisionTransitions = (json['decisionAutoTriggers'] as List<bool>)
          .map((b) => b ? TransitionType.animatedInput : TransitionType.manual)
          .toList();
    } else {
      decisionTransitions = List.filled(4, TransitionType.animatedInput); // Standardwert
    }
    
    List<Reward> rewards = [];
    if (json['rewards'] != null) {
      rewards = (json['rewards'] as List)
          .map((rewardJson) => Reward.fromJson(rewardJson))
          .toList();
    } else if (json['rewardItemId'] != null) {
      rewards.add(Reward(itemId: json['rewardItemId']));
    }

    Help help;
    if (json['help'] != null) {
      help = Help.fromJson(json['help']);
    } else {
      help = Help(
        hint1: json['hint1'],
        hint2: json['hint2'],
        solution: json['solution'],
      );
    }

    return Clue(
      code: code,
      name: json['name'],
      solved: json['solved'] ?? false,
      hasBeenViewed: json['hasBeenViewed'] ?? false,
      viewedTimestamp: json['viewedTimestamp'] != null
          ? DateTime.tryParse(json['viewedTimestamp'])
          : null,
      type: json['type'],
      content: json['content'],
      description: json['description'],
      backgroundImagePath: json['backgroundImagePath'],
      imageEffect: ImageEffect.values.firstWhere(
          (e) => e.toString() == json['imageEffect'],
          orElse: () => ImageEffect.none),
      textEffect: TextEffect.values.firstWhere(
          (e) => e.toString() == json['textEffect'],
          orElse: () => TextEffect.none),
      question: json['question'],
      riddleType: RiddleType.values.firstWhere(
          (e) => e.toString() == json['riddleType'], orElse: () {
        if (json['options'] != null && (json['options'] as List).isNotEmpty) {
          return RiddleType.multipleChoice;
        }
        return RiddleType.text;
      }),
      answer: json['answer'],
      patternAnswer: json['patternAnswer'],
      options: json['options'] != null ? List<String>.from(json['options']) : null,
      decisionNextClueCodes: json['decisionNextClueCodes'] != null ? List<String>.from(json['decisionNextClueCodes']) : null,
      help: help,
      latitude: json['latitude'],
      longitude: json['longitude'],
      radius: json['radius'],
      rewardText: json['rewardText'],
      nextClueCode: json['nextClueCode'],
      isFinalClue: json['isFinalClue'] ?? false,
      transitionType: transitionType,
      requiredItemId: json['requiredItemId'],
      timedTriggerAfterSeconds: json['timedTriggerAfterSeconds'],
      timedTriggerMessage: json['timedTriggerMessage'],
      timedTriggerRewardItemId: json['timedTriggerRewardItemId'],
      timedTriggerNextClueCode: json['timedTriggerNextClueCode'],
      itemInteractions: json['itemInteractions'] != null
          ? (json['itemInteractions'] as List)
              .map((interactionJson) => ItemInteraction.fromJson(interactionJson))
              .toList()
          : [],
      pathSteps: json['pathSteps'] != null
          ? (json['pathSteps'] as List)
              .map((stepJson) => PathStep.fromJson(stepJson))
              .toList()
          : [],
      autostartMedia: json['autostartMedia'] ?? false,
      decisionTransitions: decisionTransitions,
      allowRiddleSkip: json['allowRiddleSkip'] ?? false,
      rewards: rewards,
      itemsToRemove: json['itemsToRemove'] != null ? List<String>.from(json['itemsToRemove']) : [],
      stimulus: json['stimulus'] != null ? Stimulus.fromJson(json['stimulus']) : null,
      location: json['location'] != null ? Location.fromJson(json['location']) : null,
      mediaOptions: json['mediaOptions'] != null ? MediaOptions.fromJson(json['mediaOptions']) : const MediaOptions(),
      taskDescription: json['taskDescription'],
      shareOptions: json['shareOptions'] != null ? ShareOptions.fromJson(json['shareOptions']) : null,
      magicalScanner: json['magicalScanner'] != null ? MagicalScanner.fromJson(json['magicalScanner']) : null,
      notebookEntry: json['notebookEntry'],
      notebookTrigger: NotebookTrigger.values.firstWhere(
          (e) => e.toString() == json['notebookTrigger'],
          orElse: () => NotebookTrigger.onSolve),
      audioContentPath: json['audioContentPath'],
      audioLoop: json['audioLoop'] ?? false,
      audioVolume: (json['audioVolume'] as num?)?.toDouble() ?? 1.0,
      disableAppSounds: json['disableAppSounds'] ?? false,
    );
  }

  /// Erstellt eine Kopie dieser [Clue]-Instanz mit den angegebenen Änderungen.
  Clue copyWith({
    String? code,
    String? name,
    bool? solved,
    bool? hasBeenViewed,
    DateTime? viewedTimestamp,
    String? type,
    String? content,
    String? description,
    String? backgroundImagePath,
    ImageEffect? imageEffect,
    TextEffect? textEffect,
    String? question,
    RiddleType? riddleType,
    String? answer,
    String? patternAnswer,
    List<String>? options,
    Help? help,
    double? latitude,
    double? longitude,
    double? radius,
    String? rewardText,
    String? nextClueCode,
    bool? isFinalClue,
    TransitionType? transitionType,
    List<String>? decisionNextClueCodes,
    String? requiredItemId,
    int? timedTriggerAfterSeconds,
    String? timedTriggerMessage,
    String? timedTriggerRewardItemId,
    String? timedTriggerNextClueCode,
    List<ItemInteraction>? itemInteractions,
    List<PathStep>? pathSteps,
    bool? autostartMedia,
    List<TransitionType>? decisionTransitions,
    bool? allowRiddleSkip,
    List<Reward>? rewards,
    List<String>? itemsToRemove,
    Stimulus? stimulus,
    Location? location,
    MediaOptions? mediaOptions,
    String? taskDescription,
    ShareOptions? shareOptions,
    MagicalScanner? magicalScanner,
    String? notebookEntry,
    NotebookTrigger? notebookTrigger,
    String? audioContentPath,
    bool? audioLoop,
    double? audioVolume,
    bool? disableAppSounds,
  }) {
    return Clue(
      code: code ?? this.code,
      name: name ?? this.name,
      solved: solved ?? this.solved,
      hasBeenViewed: hasBeenViewed ?? this.hasBeenViewed,
      viewedTimestamp: viewedTimestamp ?? this.viewedTimestamp,
      type: type ?? this.type,
      content: content ?? this.content,
      description: description ?? this.description,
      backgroundImagePath: backgroundImagePath ?? this.backgroundImagePath,
      imageEffect: imageEffect ?? this.imageEffect,
      textEffect: textEffect ?? this.textEffect,
      question: question ?? this.question,
      riddleType: riddleType ?? this.riddleType,
      answer: answer ?? this.answer,
      patternAnswer: patternAnswer ?? this.patternAnswer,
      options: options ?? this.options,
      help: help ?? this.help,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      rewardText: rewardText ?? this.rewardText,
      nextClueCode: nextClueCode ?? this.nextClueCode,
      isFinalClue: isFinalClue ?? this.isFinalClue,
      transitionType: transitionType ?? this.transitionType,
      decisionNextClueCodes: decisionNextClueCodes ?? this.decisionNextClueCodes,
      requiredItemId: requiredItemId ?? this.requiredItemId,
      timedTriggerAfterSeconds: timedTriggerAfterSeconds ?? this.timedTriggerAfterSeconds,
      timedTriggerMessage: timedTriggerMessage ?? this.timedTriggerMessage,
      timedTriggerRewardItemId: timedTriggerRewardItemId ?? this.timedTriggerRewardItemId,
      timedTriggerNextClueCode: timedTriggerNextClueCode ?? this.timedTriggerNextClueCode,
      itemInteractions: itemInteractions ?? this.itemInteractions,
      pathSteps: pathSteps ?? this.pathSteps,
      autostartMedia: autostartMedia ?? this.autostartMedia,
      decisionTransitions: decisionTransitions ?? this.decisionTransitions,
      allowRiddleSkip: allowRiddleSkip ?? this.allowRiddleSkip,
      rewards: rewards ?? this.rewards,
      itemsToRemove: itemsToRemove ?? this.itemsToRemove,
      stimulus: stimulus ?? this.stimulus,
      location: location ?? this.location,
      mediaOptions: mediaOptions ?? this.mediaOptions,
      taskDescription: taskDescription ?? this.taskDescription,
      shareOptions: shareOptions ?? this.shareOptions,
      magicalScanner: magicalScanner ?? this.magicalScanner,
      notebookEntry: notebookEntry ?? this.notebookEntry,
      notebookTrigger: notebookTrigger ?? this.notebookTrigger,
      audioContentPath: audioContentPath ?? this.audioContentPath,
      audioLoop: audioLoop ?? this.audioLoop,
      audioVolume: audioVolume ?? this.audioVolume,
      disableAppSounds: disableAppSounds ?? this.disableAppSounds,
    );
  }

  /// Konvertiert die [Clue]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'solved': solved,
      'hasBeenViewed': hasBeenViewed,
      if (viewedTimestamp != null) 'viewedTimestamp': viewedTimestamp!.toIso8601String(),
      'type': type,
      'content': content,
      if (description != null) 'description': description,
      if (backgroundImagePath != null) 'backgroundImagePath': backgroundImagePath,
      'imageEffect': imageEffect.toString(),
      'textEffect': textEffect.toString(),
      if (question != null) 'question': question,
      'riddleType': riddleType.toString(),
      if (answer != null) 'answer': answer,
      if (patternAnswer != null) 'patternAnswer': patternAnswer,
      if (options != null) 'options': options,
      if (decisionNextClueCodes != null) 'decisionNextClueCodes': decisionNextClueCodes,
      'decisionTransitions': decisionTransitions.map((t) => t.toString()).toList(),
      if (help.hasHints) 'help': help.toJson(),
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
      if (rewardText != null) 'rewardText': rewardText,
      if (nextClueCode != null) 'nextClueCode': nextClueCode,
      'isFinalClue': isFinalClue,
      'transitionType': transitionType.toString(),
      if (requiredItemId != null) 'requiredItemId': requiredItemId,
      if (timedTriggerAfterSeconds != null) 'timedTriggerAfterSeconds': timedTriggerAfterSeconds,
      if (timedTriggerMessage != null) 'timedTriggerMessage': timedTriggerMessage,
      if (timedTriggerRewardItemId != null) 'timedTriggerRewardItemId': timedTriggerRewardItemId,
      if (timedTriggerNextClueCode != null) 'timedTriggerNextClueCode': timedTriggerNextClueCode,
      'itemInteractions': itemInteractions.map((i) => i.toJson()).toList(),
      'pathSteps': pathSteps.map((s) => s.toJson()).toList(),
      'autostartMedia': autostartMedia,
      'allowRiddleSkip': allowRiddleSkip,
      'rewards': rewards.map((r) => r.toJson()).toList(),
      'itemsToRemove': itemsToRemove,
      if (stimulus != null) 'stimulus': stimulus!.toJson(),
      if (location != null) 'location': location!.toJson(),
      'mediaOptions': mediaOptions.toJson(),
      if (taskDescription != null) 'taskDescription': taskDescription,
      if (shareOptions != null) 'shareOptions': shareOptions!.toJson(),
      if (magicalScanner != null) 'magicalScanner': magicalScanner!.toJson(),
      if (notebookEntry != null) 'notebookEntry': notebookEntry,
      'notebookTrigger': notebookTrigger.toString(),
      if (audioContentPath != null) 'audioContentPath': audioContentPath,
      'audioLoop': audioLoop,
      'audioVolume': audioVolume,
      'disableAppSounds': disableAppSounds,
    };
  }
}
