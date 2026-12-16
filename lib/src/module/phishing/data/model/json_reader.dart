abstract final class JsonReader {
  static Map<String, dynamic> object(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object.');
    }
    return value;
  }

  static String string(Object? value) {
    if (value is! String || value.isEmpty) {
      throw const FormatException('Expected a non-empty string.');
    }
    return value;
  }

  static String? optionalString(Object? value) =>
      value == null ? null : string(value);
  static bool boolean(Object? value) {
    if (value is! bool) throw const FormatException('Expected a boolean.');
    return value;
  }

  static int integer(Object? value) {
    if (value is! num || !value.isFinite || value != value.roundToDouble()) {
      throw const FormatException('Expected an integer.');
    }
    return value.toInt();
  }

  static double probability(Object? value) {
    if (value is! num || !value.isFinite || value < 0 || value > 1) {
      throw const FormatException('Expected probability between 0 and 1.');
    }
    return value.toDouble();
  }

  static double? optionalProbability(Object? value) =>
      value == null ? null : probability(value);

  static double finite(Object? value) {
    if (value is! num || !value.isFinite) {
      throw const FormatException('Expected a finite number.');
    }
    return value.toDouble();
  }

  static DateTime? date(Object? value) =>
      value == null ? null : DateTime.tryParse(string(value));
}
