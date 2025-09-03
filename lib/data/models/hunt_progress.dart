// lib/data/models/hunt_progress.dart

/// Repräsentiert den Fortschritt eines Spielers in einer bestimmten Schnitzeljagd.
///
/// Diese Klasse speichert alle relevanten Daten, die während einer Jagd anfallen,
/// wie z.B. Start- und Endzeit, gesammelte Items, Statistiken und Notizen.
class HuntProgress {
  /// Der Name der zugehörigen Jagd.
  final String huntName;
  /// Der Zeitpunkt, zu dem die Jagd gestartet wurde.
  DateTime? startTime;
  /// Der Zeitpunkt, zu dem die Jagd beendet wurde.
  DateTime? endTime;
  /// Die Anzahl der fehlgeschlagenen Versuche bei Rätseln.
  int failedAttempts;
  /// Die Anzahl der in Anspruch genommenen Hinweise.
  int hintsUsed;
  /// Die zurückgelegte Distanz in Metern.
  double distanceWalkedInMeters;

  /// Ein Set der IDs der gesammelten Items.
  Set<String> collectedItemIds;
  /// Ein Set der IDs der ausgelösten Geofences.
  Set<String> triggeredGeofenceIds;
  /// Manuelle Notizen des Spielers.
  String manualNotes;
  /// Automatisch generierte Log-Einträge (z.B. "Hinweis X gelöst").
  List<Map<String, String>> automaticLogEntries;
  /// Die Anzahl der übersprungenen Rätsel.
  int skippedRiddlesCount;
  
  /// Speichert den Code der zuletzt angesehenen Station.
  String? lastViewedClueCode; 

  /// Eine eindeutige ID für diesen Fortschritts-Datensatz.
  final String progressId;

  /// Erstellt eine Instanz von [HuntProgress].
  HuntProgress({
    required this.huntName,
    this.startTime,
    this.endTime,
    this.failedAttempts = 0,
    this.hintsUsed = 0,
    this.distanceWalkedInMeters = 0.0,
    this.collectedItemIds = const {},
    this.triggeredGeofenceIds = const {},
    this.manualNotes = '',
    this.automaticLogEntries = const [],
    this.skippedRiddlesCount = 0,
    this.lastViewedClueCode,
    String? progressId,
  }) : progressId = progressId ?? DateTime.now().toIso8601String();

  /// Berechnet die Dauer der Jagd.
  ///
  /// Gibt die Differenz zwischen [endTime] und [startTime] zurück, wenn beide
  /// gesetzt sind. Wenn nur [startTime] gesetzt ist, wird die Dauer bis zum
  /// aktuellen Zeitpunkt berechnet. Ansonsten wird [Duration.zero] zurückgegeben.
  Duration get duration {
    if (startTime != null && endTime != null) {
      return endTime!.difference(startTime!);
    }
    if (startTime != null) {
      return DateTime.now().difference(startTime!);
    }
    return Duration.zero;
  }

  /// Erstellt eine [HuntProgress]-Instanz aus einer JSON-Map.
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
      lastViewedClueCode: json['lastViewedClueCode'],
      progressId: json['progressId'],
    );
  }

  /// Konvertiert die [HuntProgress]-Instanz in eine JSON-Map.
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
      'lastViewedClueCode': lastViewedClueCode,
      'progressId': progressId,
    };
  }
}
