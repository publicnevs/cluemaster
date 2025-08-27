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
  NONE,
  TEXT,
  MULTIPLE_CHOICE,
  GPS,
  DECISION,
  PATH_DIRECTION,
}

enum ImageEffect {
  NONE,
  PUZZLE,
  INVERT_COLORS,
  BLACK_AND_WHITE,
  BLUR,
}

enum TextEffect {
  NONE,
  MORSE_CODE,
  REVERSE,
  NO_VOWELS,
  MIRROR_WORDS,
}

// NEU: Definiert, wie Belohnungen vergeben werden.
enum RewardType {
  AUTO, // Automatisch beim Betreten
  CHOICE, // Spieler wählt aus einer Liste
  ALL, // Alle Belohnungen auf einmal nach dem Rätsel
}

// NEU: Definiert eine Item-Belohnung
class Reward {
  final String itemId;
  final int quantity;

  Reward({required this.itemId, this.quantity = 1});

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      itemId: json['itemId'],
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'quantity': quantity,
    };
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
  final String? hint1;
  final String? hint2;
  final double? latitude;
  final double? longitude;
  final double? radius;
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
  final RewardType rewardType;
  final List<String> itemsToRemove;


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
    this.imageEffect = ImageEffect.NONE,
    this.textEffect = TextEffect.NONE,
    this.question,
    this.riddleType = RiddleType.NONE,
    this.answer,
    this.patternAnswer,
    this.options,
    this.hint1,
    this.hint2,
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
    // NEU: Initialisierer
    this.rewards = const [],
    this.rewardType = RewardType.ALL,
    this.itemsToRemove = const [],
  });

  bool get isRiddle => question != null && question!.isNotEmpty;
  bool get isGpsRiddle => isRiddle && riddleType == RiddleType.GPS;
  bool get isMultipleChoice => isRiddle && riddleType == RiddleType.MULTIPLE_CHOICE;
  bool get isDecisionRiddle => isRiddle && riddleType == RiddleType.DECISION;
  
  bool get isPathDirectionRiddle => isRiddle && riddleType == RiddleType.PATH_DIRECTION;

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
          orElse: () => ImageEffect.NONE),
      textEffect: TextEffect.values.firstWhere(
          (e) => e.toString() == json['textEffect'],
          orElse: () => TextEffect.NONE),
      question: json['question'],
      riddleType: RiddleType.values.firstWhere(
          (e) => e.toString() == json['riddleType'], orElse: () {
        if (json['options'] != null && (json['options'] as List).isNotEmpty) {
          return RiddleType.MULTIPLE_CHOICE;
        }
        return RiddleType.TEXT;
      }),
      answer: json['answer'],
      patternAnswer: json['patternAnswer'],
      options: json['options'] != null ? List<String>.from(json['options']) : null,
      decisionNextClueCodes: json['decisionNextClueCodes'] != null ? List<String>.from(json['decisionNextClueCodes']) : null,
      decisionAutoTriggers: json['decisionAutoTriggers'] != null ? List<bool>.from(json['decisionAutoTriggers']) : null,
      hint1: json['hint1'],
      hint2: json['hint2'],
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
      rewardType: RewardType.values.firstWhere(
          (e) => e.toString() == json['rewardType'],
          orElse: () => RewardType.ALL),
      itemsToRemove: json['itemsToRemove'] != null ? List<String>.from(json['itemsToRemove']) : [],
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
      if (hint1 != null) 'hint1': hint1,
      if (hint2 != null) 'hint2': hint2,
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
      // NEU: Serialisierung
      'rewards': rewards.map((r) => r.toJson()).toList(),
      'rewardType': rewardType.toString(),
      'itemsToRemove': itemsToRemove,
    };
  }
}
