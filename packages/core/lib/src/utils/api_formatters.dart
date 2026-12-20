import 'dart:math';

abstract final class ApiFormat {
  static String instant(DateTime value) => value.toUtc().toIso8601String();

  static String indianMobile(String value) {
    final String digits = value.replaceAll(RegExp('[^0-9]'), '');
    return '+91${digits.substring(digits.length - 10)}';
  }

  static T? parseEnum<T extends Enum>(List<T> values, Object? raw) {
    if (raw == null) return null;
    final String normalized = _normalize(raw.toString());
    for (final T value in values) {
      if (_normalize(value.name) == normalized) return value;
    }
    return null;
  }

  static String _normalize(String value) =>
      value.replaceAll('_', '').toLowerCase();

  static final Random _random = Random.secure();

  static String newUuid() {
    final List<int> bytes = List<int>.generate(
      16,
      (int _) => _random.nextInt(256),
    );
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final String hex = bytes
        .map((int byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
