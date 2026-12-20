T sanitizeWithType<T>(Object? value, {T? defaultValue}) {
  try {
    if (value == null || (value is String && value.trim().isEmpty)) {
      return defaultValue ?? _defaultValue<T>();
    }
    if (value case final T typedValue) {
      return typedValue;
    }
    if (T == String) return value.toString() as T;
    if (T == int) {
      return int.tryParse(value.toString()) as T? ?? defaultValue ?? 0 as T;
    }
    if (T == double) {
      return double.tryParse(value.toString()) as T? ??
          defaultValue ??
          0.0 as T;
    }
    if (T == num) {
      return num.tryParse(value.toString()) as T? ?? defaultValue ?? 0 as T;
    }
    if (T == bool) return (_parseBool(value)) as T;
    if (T == DateTime) {
      return DateTime.tryParse(value.toString()) as T? ??
          defaultValue ??
          DateTime.fromMillisecondsSinceEpoch(0) as T;
    }
  } catch (_) {
    return defaultValue ?? _defaultValue<T>();
  }
  return defaultValue ?? _defaultValue<T>();
}

T _defaultValue<T>() {
  if (T == String) return '' as T;
  if (T == int) return 0 as T;
  if (T == double) return 0.0 as T;
  if (T == num) return 0 as T;
  if (T == bool) return false as T;
  if (T == DateTime) return DateTime.fromMillisecondsSinceEpoch(0) as T;
  throw UnsupportedError("No default value for type $T");
}

bool _parseBool(Object value) {
  final String str = value.toString().toLowerCase().trim();
  return str == 'true' || str == '1' || str == 'yes';
}

String sanitize(Object? value) {
  try {
    if (value == null || value == "null" || value.toString().isEmpty) return '';
    return value.toString();
  } catch (e) {
    return '';
  }
}
