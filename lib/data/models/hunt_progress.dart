// lib/data/models/hunt_progress.dart

class HuntProgress {
  final String huntName;
  DateTime? startTime;
  DateTime? endTime;
  int failedAttempts;
  int hintsUsed;
  double distanceWalkedInMeters;

  Set<String> collectedItemIds;
  Set<String> triggeredGeofenceIds; // New: Track triggered geofences
  String manualNotes;
  List<Map<String, String>> automaticLogEntries;
  int skippedRiddlesCount;
  
  // NEU: Speichert den Code der zuletzt angesehenen Station.
  String? lastViewedClueCode; 

  final String progressId;

  HuntProgress({
    required this.huntName,
    this.startTime,
    this.endTime,
    this.failedAttempts = 0,
    this.hintsUsed = 0,
    this.distanceWalkedInMeters = 0.0,
    this.collectedItemIds = const {},
    this.triggeredGeofenceIds = const {}, // New
    this.manualNotes = '',
    this.automaticLogEntries = const [],
    this.skippedRiddlesCount = 0,
    this.lastViewedClueCode, // NEU im Konstruktor
    String? progressId,
  }) : progressId = progressId ?? DateTime.now().toIso8601String();

  Duration get duration {
    if (startTime != null && endTime != null) {
      return endTime!.difference(startTime!);
    }
    if (startTime != null) {
      return DateTime.now().difference(startTime!);
    }
    return Duration.zero;
  }

  factory HuntProgress.fromJson(Map<String, dynamic> json) {
    return HuntProgress(
      huntName: json['huntName'],
      startTime: json['startTime'] != null ? DateTime.parse(json['startTime']) : null,
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      failedAttempts: json['failedAttempts'] ?? 0,
      hintsUsed: json['hintsUsed'] ?? 0,
      distanceWalkedInMeters: (json['distanceWalkedInMeters'] as num?)?.toDouble() ?? 0.0,
      collectedItemIds: json['collectedItemIds'] != null
          ? Set<String>.from(json['collectedItemIds'])
          : {},
      triggeredGeofenceIds: json['triggeredGeofenceIds'] != null
          ? Set<String>.from(json['triggeredGeofenceIds'])
          : {},
      manualNotes: json['manualNotes'] ?? json['notebookContent'] ?? '', 
      automaticLogEntries: json['automaticLogEntries'] != null
          ? List<Map<String, String>>.from(
              (json['automaticLogEntries'] as List).map((item) => Map<String, String>.from(item)))
          : [],
      skippedRiddlesCount: json['skippedRiddlesCount'] ?? 0,
      lastViewedClueCode: json['lastViewedClueCode'], // NEU in fromJson
      progressId: json['progressId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'huntName': huntName,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'failedAttempts': failedAttempts,
      'hintsUsed': hintsUsed,
      'distanceWalkedInMeters': distanceWalkedInMeters,
      'collectedItemIds': collectedItemIds.toList(),
      'triggeredGeofenceIds': triggeredGeofenceIds.toList(),
      'manualNotes': manualNotes,
      'automaticLogEntries': automaticLogEntries,
      'skippedRiddlesCount': skippedRiddlesCount,
      'lastViewedClueCode': lastViewedClueCode, // NEU in toJson
      'progressId': progressId,
    };
  }
}
