// lib/data/models/clue.dart

// HINZUGEFÜGT: Eine Klasse für einen einzelnen Schritt der Wegbeschreibung
class PathStep {
  final String direction; // z.B. "Nord", "Südost"
  final int distance; // in Metern

  PathStep({required this.direction, required this.distance});

  factory PathStep.fromJson(Map<String, dynamic> json) {
    return PathStep(
      direction: json['direction'],
      distance: json['distance'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'direction': direction,
      'distance': distance,
    };
  }
}


// Eine Klasse, die eine einzelne "Wenn-Dann-Regel" für ein Item definiert.
class ItemInteraction {
  final String itemId; // WENN dieses Item benutzt wird...
  final String successContent; // DANN ist das der neue Inhalt...
  final String successContentType; // ...vom Typ 'image' oder 'text'.
  final String? successDescription; // Optional: Ein neuer Beschreibungstext.
  final String? failureMessage; // Optional: Eine Nachricht für falsche Items.
  bool hasBeenUsed; // Speichert, ob diese Interaktion schon ausgelöst wurde.

  ItemInteraction({
    required this.itemId,
    required this.successContent,
    required this.successContentType,
    this.successDescription,
    this.failureMessage,
    this.hasBeenUsed = false,
  });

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

enum RiddleType {
  none,
  text,
  multipleChoice,
  gps,
  decision,
  pathDirection,
  riddle, // Added for generic riddle type
}

enum ImageEffect {
  none,
  invertColors,
  blackAndWhite,
  timeTrigger, 
  mosaic, 
  puzzle,
  polaroid, // NEU
}

enum TextEffect {
  none,
  morseCode,
  reverse,
  noVowels,
  mirrorWords,
}

// NEU: Definiert, wie Belohnungen vergeben werden.
enum RewardType {
  auto, // Automatisch beim Betreten
  all, // Alle Belohnungen auf einmal nach dem Rätsel
}

// NEU: Definiert eine Item-Belohnung
class Reward {
  final String itemId;
  final int quantity;
  final RewardType rewardType;

  Reward({required this.itemId, this.quantity = 1, this.rewardType = RewardType.all});

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      itemId: json['itemId'],
      quantity: json['quantity'] ?? 1,
      rewardType: RewardType.values.firstWhere(
          (e) => e.toString() == json['rewardType'],
          orElse: () => RewardType.all),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'quantity': quantity,
      'rewardType': rewardType.toString(),
    };
  }
}

// NEU: Klasse für gestaffelte Hilfe
class Help {
  final String? hint1;
  final String? hint2;
  final String? solution;

  const Help({this.hint1, this.hint2, this.solution});

  factory Help.fromJson(Map<String, dynamic> json) {
    return Help(
      hint1: json['hint1'],
      hint2: json['hint2'],
      solution: json['solution'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (hint1 != null) 'hint1': hint1,
      if (hint2 != null) 'hint2': hint2,
      if (solution != null) 'solution': solution,
    };
  }

  bool get hasHints => hint1 != null || hint2 != null || solution != null;
}

// NEU: Klasse für den Stimulus einer GPS-Station
class Stimulus {
  final String type;
  final String content;
  final String? description;

  Stimulus({required this.type, required this.content, this.description});

  factory Stimulus.fromJson(Map<String, dynamic> json) {
    return Stimulus(
      type: json['type'],
      content: json['content'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'content': content,
      if (description != null) 'description': description,
    };
  }
}

// NEU: Klasse für die Location einer GPS-Station
class Location {
  final double latitude;
  final double longitude;
  final double radius;

  Location({required this.latitude, required this.longitude, required this.radius});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: json['latitude'],
      longitude: json['longitude'],
      radius: json['radius'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
    };
  }
}

// NEU: Klasse für Medienoptionen
class MediaOptions {
  final bool loop;
  final double volume; // Added
  final bool hideControls;

  const MediaOptions({this.loop = false, this.volume = 1.0, this.hideControls = false}); // Added volume default

  factory MediaOptions.fromJson(Map<String, dynamic> json) {
    return MediaOptions(
      loop: json['loop'] ?? false,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0, // Added volume deserialization
      hideControls: json['hideControls'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'loop': loop,
      'volume': volume, // Added volume serialization
      'hideControls': hideControls,
    };
  }
}

// NEU: Klasse für Share-Optionen
class ShareOptions {
  final String method;
  final String shareText;
  final String? recipient;

  ShareOptions({required this.method, required this.shareText, this.recipient});

  factory ShareOptions.fromJson(Map<String, dynamic> json) {
    return ShareOptions(
      method: json['method'],
      shareText: json['shareText'],
      recipient: json['recipient'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'shareText': shareText,
      if (recipient != null) 'recipient': recipient,
    };
  }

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

// NEU: Klasse für den Magischen Scanner
class MagicalScanner {
  final int scanTimeS;
  final String movementSensitivity;
  final double videoVolume;
  final bool tapToPause;
  final String? inventoryItem;
  final String? introText;
  final int? timeoutS; // NEU
  final String? rewardText; // NEU

  const MagicalScanner({
    this.scanTimeS = 10,
    this.movementSensitivity = 'medium',
    this.videoVolume = 1.0,
    this.tapToPause = true,
    this.inventoryItem,
    this.introText,
    this.timeoutS, // NEU
    this.rewardText, // NEU
  });

  factory MagicalScanner.fromJson(Map<String, dynamic> json) {
    return MagicalScanner(
      scanTimeS: json['scan_time_s'] ?? 10,
      movementSensitivity: json['movement_sensitivity'] ?? 'medium',
      videoVolume: json['video_volume'] ?? 1.0,
      tapToPause: json['tap_to_pause'] ?? true,
      inventoryItem: json['inventory_item'],
      introText: json['introText'],
      timeoutS: json['timeoutS'], // NEU
      rewardText: json['rewardText'], // NEU
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scan_time_s': scanTimeS,
      'movement_sensitivity': movementSensitivity,
      'video_volume': videoVolume,
      'tap_to_pause': tapToPause,
      if (inventoryItem != null) 'inventory_item': inventoryItem,
      if (introText != null) 'introText': introText,
      if (timeoutS != null) 'timeoutS': timeoutS, // NEU
      if (rewardText != null) 'rewardText': rewardText, // NEU
    };
  }

  MagicalScanner copyWith({
    int? scanTimeS,
    String? movementSensitivity,
    double? videoVolume,
    bool? tapToPause,
    String? inventoryItem,
    String? introText,
    int? timeoutS, // NEU
    String? rewardText, // NEU
  }) {
    return MagicalScanner(
      scanTimeS: scanTimeS ?? this.scanTimeS,
      movementSensitivity: movementSensitivity ?? this.movementSensitivity,
      videoVolume: videoVolume ?? this.videoVolume,
      tapToPause: tapToPause ?? this.tapToPause,
      inventoryItem: inventoryItem ?? this.inventoryItem,
      introText: introText ?? this.introText,
      timeoutS: timeoutS ?? this.timeoutS, // NEU
      rewardText: rewardText ?? this.rewardText, // NEU
    );
  }
}

class Clue {
  final String code;
  final String? name;
  bool solved;
  bool hasBeenViewed;
  DateTime? viewedTimestamp;

  final String type;
  final String content;
  final String? description;
  final String? backgroundImagePath;
  final ImageEffect imageEffect;
  final TextEffect textEffect;
  final String? question;
  final RiddleType riddleType;
  final String? answer;
  final String? patternAnswer;
  final List<String>? options;
  final Help help; // ERSETZT hint1, hint2
  final double? latitude; // VERALTET, wird durch 'location' ersetzt
  final double? longitude; // VERALTET, wird durch 'location' ersetzt
  final double? radius; // VERALTET, wird durch 'location' ersetzt
  final String? rewardText;
  final String? nextClueCode;
  final bool isFinalClue;
  final bool autoTriggerNextClue;
  final List<String>? decisionNextClueCodes;
  final String? rewardItemId; // VERALTET, wird durch 'rewards' ersetzt
  final String? requiredItemId;
  final int? timedTriggerAfterSeconds;
  final String? timedTriggerMessage;
  final String? timedTriggerRewardItemId;
  final String? timedTriggerNextClueCode;
  final List<ItemInteraction> itemInteractions;
  final List<PathStep> pathSteps;
  final bool autostartMedia;

  final List<bool>? decisionAutoTriggers;
  final bool allowRiddleSkip;

  // NEU: Item-Management
  final List<Reward> rewards;
  final List<String> itemsToRemove;

  // NEU: GPS-Station Felder
  final Stimulus? stimulus;
  final Location? location;
  final MediaOptions mediaOptions;

  // NEU: Foto-Aufgabe Felder
  final String? taskDescription;
  final ShareOptions? shareOptions;

  // NEU: Magischer Scanner Feld
  final MagicalScanner? magicalScanner;
  final String? notebookEntry;
  final String? audioContentPath;
  final bool audioLoop;
  final double audioVolume;
  final bool disableAppSounds;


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
    this.autoTriggerNextClue = true,
    this.rewardItemId,
    this.requiredItemId,
    this.timedTriggerAfterSeconds,
    this.timedTriggerMessage,
    this.timedTriggerRewardItemId,
    this.timedTriggerNextClueCode,
    this.decisionNextClueCodes,
    this.itemInteractions = const [],
    this.pathSteps = const [],
    this.autostartMedia = false,
    this.decisionAutoTriggers,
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
    this.audioContentPath,
    this.audioLoop = false,
    this.audioVolume = 1.0,
    this.disableAppSounds = false,
  });

  bool get isRiddle => question != null && question!.isNotEmpty;
  bool get isGpsRiddle => isRiddle && riddleType == RiddleType.gps;
  bool get isMultipleChoice => isRiddle && riddleType == RiddleType.multipleChoice;
  bool get isDecisionRiddle => isRiddle && riddleType == RiddleType.decision;
  
  bool get isPathDirectionRiddle => isRiddle && riddleType == RiddleType.pathDirection;

  factory Clue.fromJson(String code, Map<String, dynamic> json) {
    // Migrationslogik für das alte 'rewardItemId'
    List<Reward> rewards = [];
    if (json['rewards'] != null) {
      rewards = (json['rewards'] as List)
          .map((rewardJson) => Reward.fromJson(rewardJson))
          .toList();
    } else if (json['rewardItemId'] != null) {
      // Wenn nur das alte Feld existiert, erstelle eine Belohnung daraus
      rewards.add(Reward(itemId: json['rewardItemId']));
    }

    // Migrationslogik für gestaffelte Hilfe
    Help help;
    if (json['help'] != null) {
      help = Help.fromJson(json['help']);
    } else {
      help = Help(
        hint1: json['hint1'],
        hint2: json['hint2'],
        solution: json['solution'], // 'solution' könnte auch auf oberster Ebene existieren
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
      decisionAutoTriggers: json['decisionAutoTriggers'] != null ? List<bool>.from(json['decisionAutoTriggers']) : null,
      help: help, // ERSETZT hint1, hint2
      latitude: json['latitude'],
      longitude: json['longitude'],
      radius: json['radius'],
      rewardText: json['rewardText'],
      nextClueCode: json['nextClueCode'],
      isFinalClue: json['isFinalClue'] ?? false,
      autoTriggerNextClue: json['autoTriggerNextClue'] ?? true,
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
      allowRiddleSkip: json['allowRiddleSkip'] ?? false,
      // NEU: Deserialisierung
      rewards: rewards,
      itemsToRemove: json['itemsToRemove'] != null ? List<String>.from(json['itemsToRemove']) : [],
      stimulus: json['stimulus'] != null ? Stimulus.fromJson(json['stimulus']) : null,
      location: json['location'] != null ? Location.fromJson(json['location']) : null,
      mediaOptions: json['mediaOptions'] != null ? MediaOptions.fromJson(json['mediaOptions']) : const MediaOptions(),
      taskDescription: json['taskDescription'],
      shareOptions: json['shareOptions'] != null ? ShareOptions.fromJson(json['shareOptions']) : null,
      magicalScanner: json['magicalScanner'] != null ? MagicalScanner.fromJson(json['magicalScanner']) : null,
      notebookEntry: json['notebookEntry'],
      audioContentPath: json['audioContentPath'],
      audioLoop: json['audioLoop'] ?? false,
      audioVolume: (json['audioVolume'] as num?)?.toDouble() ?? 1.0,
      disableAppSounds: json['disableAppSounds'] ?? false,
    );
  }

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
      if (decisionAutoTriggers != null) 'decisionAutoTriggers': decisionAutoTriggers,
      if (help.hasHints) 'help': help.toJson(),
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
      if (rewardText != null) 'rewardText': rewardText,
      if (nextClueCode != null) 'nextClueCode': nextClueCode,
      'isFinalClue': isFinalClue,
      'autoTriggerNextClue': autoTriggerNextClue,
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
      if (audioContentPath != null) 'audioContentPath': audioContentPath,
      'audioLoop': audioLoop,
      'audioVolume': audioVolume,
      'disableAppSounds': disableAppSounds,
    };
  }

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
    bool? autoTriggerNextClue,
    List<String>? decisionNextClueCodes,
    String? rewardItemId, // VERALTET
    String? requiredItemId,
    int? timedTriggerAfterSeconds,
    String? timedTriggerMessage,
    String? timedTriggerRewardItemId,
    String? timedTriggerNextClueCode,
    List<ItemInteraction>? itemInteractions,
    List<PathStep>? pathSteps,
    bool? autostartMedia,
    List<bool>? decisionAutoTriggers,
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
    String? audioContentPath, // NEW
    bool? audioLoop, // NEW
    double? audioVolume, // NEW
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
      autoTriggerNextClue: autoTriggerNextClue ?? this.autoTriggerNextClue,
      decisionNextClueCodes: decisionNextClueCodes ?? this.decisionNextClueCodes,
      rewardItemId: rewardItemId ?? this.rewardItemId,
      requiredItemId: requiredItemId ?? this.requiredItemId,
      timedTriggerAfterSeconds: timedTriggerAfterSeconds ?? this.timedTriggerAfterSeconds,
      timedTriggerMessage: timedTriggerMessage ?? this.timedTriggerMessage,
      timedTriggerRewardItemId: timedTriggerRewardItemId ?? this.timedTriggerRewardItemId,
      timedTriggerNextClueCode: timedTriggerNextClueCode ?? this.timedTriggerNextClueCode,
      itemInteractions: itemInteractions ?? this.itemInteractions,
      pathSteps: pathSteps ?? this.pathSteps,
      autostartMedia: autostartMedia ?? this.autostartMedia,
      decisionAutoTriggers: decisionAutoTriggers ?? this.decisionAutoTriggers,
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
      audioContentPath: audioContentPath ?? this.audioContentPath,
      audioLoop: audioLoop ?? this.audioLoop,
      audioVolume: audioVolume ?? this.audioVolume,
      disableAppSounds: disableAppSounds ?? this.disableAppSounds,
    );
  }
}
