// lib/data/models/hunt_progress.dart

class HuntProgress {
  final String huntName;
  DateTime? startTime;
  DateTime? endTime;
  int failedAttempts;
  int hintsUsed;
  double distanceWalkedInMeters;

  Set<String> collectedItemIds;

  // ============================================================
  // NEU: Feld für die Notizen des Spielers
  // ============================================================
  String notebookContent;

  final String progressId;

  HuntProgress({
    required this.huntName,
    this.startTime,
    this.endTime,
    this.failedAttempts = 0,
    this.hintsUsed = 0,
    this.distanceWalkedInMeters = 0.0,
    this.collectedItemIds = const {},
    // NEU: Initialisiert das Notizbuch als leeren String.
    this.notebookContent = '',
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
      // NEU: Liest die Notizen aus der JSON-Datei (mit Fallback).
      notebookContent: json['notebookContent'] ?? '',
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
      // NEU: Schreibt die Notizen in die JSON-Datei.
      'notebookContent': notebookContent,
      'progressId': progressId,
    };
  }
}