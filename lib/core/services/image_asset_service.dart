// lib/core/services/image_asset_service.dart

/// Ein zentraler Service zur Verwaltung der Zuordnung von Item-IDs zu Bild-Assets.
///
/// Diese Klasse entkoppelt die Logik der Item-Daten von der Darstellung.
/// Anstatt Bildpfade direkt in den Item-Modellen zu speichern, wird hier eine
/// zentrale Zuordnung (Mapping) gepflegt. Dies erleichtert die Wartung und
/// das Austauschen von Grafiken, ohne die Kerndaten der Items anfassen zu müssen.
class ImageAssetService {
  /// Der Pfad zur Standard-Grafik, die angezeigt wird, wenn für eine Item-ID
  /// kein spezifisches Bild in der [itemThumbnails]-Map hinterlegt ist.
  static const String _placeholder = 'assets/items/placeholder.png';

  /// Eine statische Map, die Item-IDs direkt auf ihre Bild-Dateipfade im
  /// `assets`-Ordner abbildet.
  ///
  /// Diese Map ist die zentrale Wahrheit für die Darstellung von Item-Thumbnails.
  /// Neue Items, die ein Thumbnail benötigen, müssen hier mit ihrer ID und dem
  /// entsprechenden Asset-Pfad eingetragen werden.
  static const Map<String, String> itemThumbnails = {
    // Werkzeuge & Info-Items
    'tool_flashlight': 'assets/images/item_flashlight.png',
    'tool_caesar_cipher': 'assets/images/item_cipher_disk.png',
    'info_morse_alphabet': 'assets/images/item_morse_chart.png',

    // Flavor-Items & Red Herrings
    'flavor_water_bottle': 'assets/images/item_water_bottle.png',
    'flavor_snack_bar': 'assets/images/item_snack_bar.png',
    'flavor_pen_set': 'assets/images/item_pen_set.png',
    'flavor_strange_key': 'assets/images/item_rusty_key.png',
    'flavor_crumpled_note': 'assets/images/item_crumpled_note.png',
    'flavor_worn_coin': 'assets/images/item_worn_coin.png',
    'flavor_broken_radio': 'assets/images/item_broken_radio.png',
    'flavor_single_glove': 'assets/images/item_single_glove.png',
    'flavor_undeveloped_film': 'assets/images/item_undeveloped_film.png',
  };

  /// Gibt den korrekten Thumbnail-Pfad für eine gegebene Item-ID zurück.
  ///
  /// Sucht in der [itemThumbnails]-Map nach der übergebenen [itemId].
  /// Wenn ein Eintrag gefunden wird, wird der entsprechende Pfad zurückgegeben.
  /// Andernfalls wird der Pfad zum [_placeholder]-Bild zurückgegeben.
  ///
  /// - [itemId]: Die ID des Items, für das der Thumbnail-Pfad benötigt wird.
  ///
  /// Gibt den Asset-Pfad als [String] zurück.
  static String getThumbnailPath(String itemId) {
    return itemThumbnails[itemId] ?? _placeholder;
  }
}