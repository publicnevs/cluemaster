// lib/core/services/image_asset_service.dart

/// Ein zentraler Service zur Verwaltung der Zuordnung von Item-IDs zu ihren Bild-Assets.
/// Dies macht die Verwaltung von Thumbnails übersichtlich und einfach zu warten.
class ImageAssetService {
  
  /// Die Standard-Grafik, falls für ein Item kein spezifisches Bild hinterlegt ist.
  static const String _placeholder = 'assets/items/placeholder.png';

  /// Eine statische Map, die Item-IDs direkt auf ihre Dateipfade im assets-Ordner abbildet.
  static const Map<String, String> itemThumbnails = {
    // Werkzeuge & Info-Items (Hier könntest du auch spezifische Bilder hinterlegen)
    'tool_flashlight': 'assets/items/placeholder.png',
    'tool_caesar_cipher': 'assets/items/placeholder.png',
    'info_morse_alphabet': 'assets/items/placeholder.png',

    // NEU: Verweise auf deine erstellten Flavor-Item-Bilder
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

  /// Eine Helfer-Funktion, die den korrekten Thumbnail-Pfad für eine gegebene Item-ID zurückgibt.
  /// 
  /// Wenn für die ID kein spezifischer Pfad in der Map gefunden wird,
  /// wird der Standard-Platzhalter zurückgegeben.
  static String getThumbnailPath(String itemId) {
    return itemThumbnails[itemId] ?? _placeholder;
  }
}