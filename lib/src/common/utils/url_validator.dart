abstract final class UrlValidator {
  static String normalize(String input) {
    var value = input.trim();
    if (value.isEmpty) throw const FormatException('Enter a website URL.');
    if (value.length > 2048) {
      throw const FormatException('URL must be at most 2048 characters.');
    }
    if (RegExp(r'\s|[\x00-\x1f\x7f\\]').hasMatch(value) ||
        RegExp(r'%(?![0-9a-fA-F]{2})').hasMatch(value)) {
      throw const FormatException('This URL contains invalid characters.');
    }
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:').hasMatch(value)) {
      value = 'https://$value';
    }
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      throw const FormatException(
        'Use a valid HTTP or HTTPS website URL without credentials.',
      );
    }
    try {
      if (uri.port < 1 || uri.port > 65535) {
        throw const FormatException('Invalid URL port.');
      }
    } on FormatException {
      throw const FormatException('Invalid URL port.');
    }
    if (value.length > 2048) {
      throw const FormatException(
        'URL must be at most 2048 characters including https://.',
      );
    }
    return uri.toString();
  }

  static String? error(String value) {
    try {
      normalize(value);
      return null;
    } on FormatException catch (e) {
      return e.message;
    }
  }
}
