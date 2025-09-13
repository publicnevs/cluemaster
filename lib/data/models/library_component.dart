import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/data/models/hunt.dart';
import 'package:clue_master/data/models/item.dart';
import 'package:uuid/uuid.dart';

enum LibraryComponentType { station, geofence, item }

/// Repräsentiert einen einzelnen, wiederverwendbaren Baustein in der Server-Bibliothek.
class LibraryComponent {
  final String uuid;
  final LibraryComponentType type;
  final String displayName;
  final String description;
  final List<String> tags;
  final String author;
  final DateTime createdAt;
  final int version;
  final Map<String, dynamic>? data; // Die eigentlichen JSON-Daten (optional)

  LibraryComponent({
    required this.uuid,
    required this.type,
    required this.displayName,
    required this.description,
    required this.tags,
    required this.author,
    required this.createdAt,
    this.version = 1,
    this.data,
  });

  /// Factory, um einen neuen Bibliotheks-Baustein aus einem existierenden App-Objekt zu erstellen.
  factory LibraryComponent.fromComponent({
    required LibraryComponentType type,
    required String displayName,
    required String description,
    required List<String> tags,
    required String author,
    required Map<String, dynamic> componentData,
  }) {
    return LibraryComponent(
      uuid: const Uuid().v4(),
      type: type,
      displayName: displayName,
      description: description,
      tags: tags,
      author: author,
      createdAt: DateTime.now(),
      data: componentData,
    );
  }

  /// Erstellt ein LibraryComponent-Objekt aus einer JSON-Map vom Server.
  factory LibraryComponent.fromJson(Map<String, dynamic> json) {
    // *** KORREKTUR & VERBESSERUNG ***
    // Verwendet `tryParse`, um einen Absturz bei ungültigem Datumsformat zu verhindern.
    // Falls das Datum ungültig ist oder fehlt, wird die aktuelle Zeit als Fallback verwendet.
    final createdAtDate = DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now();

    return LibraryComponent(
      uuid: json['uuid'] ?? '',
      // Vergleicht mit dem .name Property des Enums für mehr Sicherheit.
      // Falls der Typ unbekannt ist, wird "station" als sicherer Standardwert angenommen.
      type: LibraryComponentType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => LibraryComponentType.station,
      ),
      displayName: json['displayName'] ?? 'Unbekannter Baustein',
      description: json['description'] ?? '',
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
      author: json['author'] ?? 'Unbekannt',
      createdAt: createdAtDate, // Verwendet das sicher geparste Datum.
      version: json['version'] ?? 1,
      // Das 'data'-Feld ist optional, da es in der Listenansicht fehlt.
      data: json.containsKey('data') ? Map<String, dynamic>.from(json['data']) : null,
    );
  }

  /// Konvertiert das Objekt in eine JSON-Map für den Upload zum Server.
  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      // *** VERBESSERUNG ***
      // Sendet den reinen Enum-Namen (z.B. "station") anstatt der vollen String-Repräsentation.
      // Das ist sauberer und passt besser zur Server-Logik.
      'type': type.name,
      'displayName': displayName,
      'description': description,
      'tags': tags,
      'author': author,
      'createdAt': createdAt.toIso8601String(),
      'version': version,
      if (data != null) 'data': data,
    };
  }

  // Helfer-Getter, um einfach auf die typisierten Daten zuzugreifen.
  Clue? get stationData {
    if (type == LibraryComponentType.station && data != null) {
      // Erstellt ein Clue-Objekt aus den Daten des Bausteins.
      return Clue.fromJson('DUMMY_CODE_FROM_LIBRARY', data!);
    }
    return null;
  }

  GeofenceTrigger? get geofenceData {
     if (type == LibraryComponentType.geofence && data != null) {
      // Erstellt ein GeofenceTrigger-Objekt aus den Daten des Bausteins.
      return GeofenceTrigger.fromJson(data!);
    }
    return null;
  }

  Item? get itemData {
     if (type == LibraryComponentType.item && data != null) {
      // Erstellt ein Item-Objekt aus den Daten des Bausteins.
      return Item.fromJson(data!);
    }
    return null;
  }
}

