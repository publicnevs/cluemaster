// lib/utils/uri_path_helper.dart
import 'dart:io';

/// Converts a file URI string to a valid, platform-correct file path.
/// Handles the incorrect behavior of `toFilePath()` on Windows.
String uriToCorrectFilePath(String uriString) {
  Uri uri = Uri.parse(uriString);
  // The built-in toFilePath method is unreliable on Windows.
  if (Platform.isWindows) {
    String path = uri.path;
    // Remove the leading slash for drive letters (e.g., /C:/ becomes C:/)
    if (path.startsWith('/') && path.length > 2 && path[2] == ':') {
      path = path.substring(1);
    }
    // Decode URL-encoded characters like %20 for spaces
    return Uri.decodeComponent(path);
  }
  // For other platforms, the default method is reliable.
  return uri.toFilePath();
}