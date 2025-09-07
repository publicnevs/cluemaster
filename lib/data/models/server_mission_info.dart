// lib/data/models/server_mission_info.dart

/// Ein Datenmodell, das die Statusinformationen einer einzelnen Mission
/// vom Server repräsentiert.
class ServerMissionInfo {
  final String fileName;
  final bool isLocked;
  final String? lockedBy; // Optional: Information, wer/was die Mission gesperrt hat

  ServerMissionInfo({
    required this.fileName,
    required this.isLocked,
    this.lockedBy,
  });

  /// Erstellt eine Instanz aus einer JSON-Map, die vom Server kommt.
  factory ServerMissionInfo.fromJson(Map<String, dynamic> json) {
    return ServerMissionInfo(
      fileName: json['filename'] ?? 'unbekannt.cluemaster',
      isLocked: json['locked'] ?? false,
      lockedBy: json['locked_by'],
    );
  }
}
