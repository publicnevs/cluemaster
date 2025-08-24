// lib/core/services/code_generator_service.dart

import 'dart:math';

/// A service to generate unique, random codes for stations.
class CodeGeneratorService {
  static const String _chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  static final Random _rnd = Random();

  /// Generates a unique 6-character alphanumeric code.
  ///
  /// It checks against a list of existing codes to ensure uniqueness.
  /// If a collision occurs, it retries until a unique code is found.
  static String generateUniqueCode(List<String> existingCodes) {
    String code;
    do {
      code = String.fromCharCodes(Iterable.generate(
        6,
        (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length)),
      ));
    } while (existingCodes.contains(code));
    return code;
  }
}
