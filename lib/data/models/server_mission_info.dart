// lib/data/models/server_mission_info.dart

class ServerMissionInfo {
  final String fileName;
  final bool isLocked;
  final String? lockedBy;

  ServerMissionInfo({
    required this.fileName,
    required this.isLocked,
    this.lockedBy,
  });

  factory ServerMissionInfo.fromJson(Map<String, dynamic> json) {
    return ServerMissionInfo(
      // KORREKTUR: Stellt sicher, dass der Schlüssel 'fileName' exakt mit dem JSON
      // vom Server übereinstimmt, um den "unbekannt"-Fehler zu beheben.
      // Ein Fallback wird hinzugefügt, um Abstürze bei unerwarteten Daten zu vermeiden.
      fileName: json['fileName'] ?? 'unbekannt.cluemaster',
      isLocked: json['isLocked'] ?? false,
      lockedBy: json['lockedBy'],
    );
  }
}

