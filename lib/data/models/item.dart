// lib/data/models/item.dart

/// Definiert die übergeordnete Kategorie eines Items.
enum ItemCategory {
  /// Ein normales, jagd-spezifisches Item (Text, Bild etc.).
  REGULAR,
  /// Ein globales Nachschlagewerk (z.B. Morse-Alphabet), das immer verfügbar ist.
  INFO,
  /// Ein globales, interaktives Werkzeug (z.B. Taschenlampe), das immer verfügbar ist.
  INTERACTIVE,
}

/// Definiert den Typ des Inhalts, den ein Item repräsentiert.
enum ItemContentType {
  /// Textueller Inhalt.
  text,
  /// Bild-Inhalt.
  image,
  /// Audio-Inhalt.
  audio,
  /// Video-Inhalt.
  video,
  /// Ein interaktives Widget.
  interactive_widget
}

/// Repräsentiert ein Item, das Spieler während einer Schnitzeljagd finden und
/// in ihrem Inventar verwalten können.
class Item {
  /// Die eindeutige ID des Items.
  final String id;
  /// Der Name des Items, der in der UI angezeigt wird.
  final String name;
  /// Der Pfad zum Thumbnail-Bild des Items in den Assets.
  final String thumbnailPath;
  /// Der Typ des Hauptinhalts dieses Items.
  final ItemContentType contentType;
  /// Der eigentliche Inhalt des Items (z.B. Text, Dateipfad, Widget-Name).
  final String content;
  /// Eine kurze Beschreibung des Items.
  final String? description;
  /// Ein detaillierterer Text, der bei der Untersuchung des Items angezeigt wird.
  final String? examineText;
  /// Die Kategorie, zu der das Item gehört.
  final ItemCategory itemCategory;
  /// Gibt an, ob dieses Item standardmäßig zu den Start-Items einer neuen Jagd gehört.
  final bool isDefaultStartingItem;

  /// Erstellt eine Instanz von [Item].
  const Item({
    required this.id,
    required this.name,
    required this.thumbnailPath,
    required this.contentType,
    required this.content,
    this.description,
    this.examineText,
    this.itemCategory = ItemCategory.REGULAR,
    this.isDefaultStartingItem = false,
  });

  /// Erstellt eine [Item]-Instanz aus einer JSON-Map.
  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'],
      thumbnailPath: json['thumbnailPath'],
      contentType: ItemContentType.values.firstWhere(
        (e) => e.toString() == json['contentType'],
        orElse: () => ItemContentType.text,
      ),
      content: json['content'],
      description: json['description'],
      examineText: json['examineText'],
      itemCategory: ItemCategory.values.firstWhere(
        (e) => e.toString() == json['itemCategory'],
        orElse: () => ItemCategory.REGULAR,
      ),
      isDefaultStartingItem: json['isDefaultStartingItem'] ?? false,
    );
  }

  /// Konvertiert die [Item]-Instanz in eine JSON-Map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'thumbnailPath': thumbnailPath,
      'contentType': contentType.toString(),
      'content': content,
      'description': description,
      'examineText': examineText,
      'itemCategory': itemCategory.toString(),
      'isDefaultStartingItem': isDefaultStartingItem,
    };
  }
}
