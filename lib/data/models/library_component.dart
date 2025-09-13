// lib/data/models/library_component.dart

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
  final Map<String, dynamic> data; // Die eigentlichen JSON-Daten der Station, des Items etc.

  LibraryComponent({
    required this.uuid,
    required this.type,
    required this.displayName,
    required this.description,
    required this.tags,
    required this.author,
    required this.createdAt,
    this.version = 1,
    required this.data,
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
    return LibraryComponent(
      uuid: json['uuid'],
      type: LibraryComponentType.values.firstWhere((e) => e.toString() == json['type']),
      displayName: json['displayName'],
      description: json['description'],
      tags: List<String>.from(json['tags']),
      author: json['author'],
      createdAt: DateTime.parse(json['createdAt']),
      version: json['version'] ?? 1,
      data: Map<String, dynamic>.from(json['data']),
    );
  }

  /// Konvertiert das Objekt in eine JSON-Map für den Upload zum Server.
  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'type': type.toString(),
      'displayName': displayName,
      'description': description,
      'tags': tags,
      'author': author,
      'createdAt': createdAt.toIso8601String(),
      'version': version,
      'data': data,
    };
  }

  // Helfer-Getter, um einfach auf die typisierten Daten zuzugreifen
  Clue? get stationData {
    if (type == LibraryComponentType.station) {
      // Der Code ist nicht Teil der Daten, daher wird ein Dummy-Code verwendet,
      // da er beim Import sowieso neu generiert wird.
      return Clue.fromJson('DUMMY_CODE', data);
    }
    return null;
  }

  GeofenceTrigger? get geofenceData {
     if (type == LibraryComponentType.geofence) {
      return GeofenceTrigger.fromJson(data);
    }
    return null;
  }

  Item? get itemData {
     if (type == LibraryComponentType.item) {
      return Item.fromJson(data);
    }
    return null;
  }
}
