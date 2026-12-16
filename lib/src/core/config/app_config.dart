import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class AppConfig {
  // Bundled configuration is loaded before Dio is created.
  static String get apiKey => (_env('APP_API_KEY') ?? '').trim();
  static const pollInterval = Duration(
    milliseconds: int.fromEnvironment(
      'APP_POLL_INTERVAL_MS',
      defaultValue: 2000,
    ),
  );
  static const scanTimeout = Duration(
    seconds: int.fromEnvironment('APP_SCAN_TIMEOUT_SECONDS', defaultValue: 180),
  );

  static Future<void> load() async {
    if (!dotenv.isInitialized) await dotenv.load(fileName: '.env');
  }

  static String? _env(String name) =>
      dotenv.isInitialized ? dotenv.maybeGet(name) : null;

  static bool get allowHttp {
    final raw = _env('APP_ALLOW_HTTP');
    if (raw == null) return kDebugMode;
    if (raw.toLowerCase() == 'true') return true;
    if (raw.toLowerCase() == 'false') return false;
    throw const FormatException('APP_ALLOW_HTTP must be true or false.');
  }

  static String get baseUrl {
    final value = _env('APP_API_BASE_URL');
    if (value == null || value.trim().isEmpty) {
      throw const FormatException('Set APP_API_BASE_URL in .env.');
    }
    return validateBaseUrl(value);
  }

  static String validateBaseUrl(String value) {
    final normalized = value.trim();
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        RegExp(r'\s|[\x00-\x1f\x7f\\]').hasMatch(normalized) ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      throw const FormatException(
        'Use an IP address or HTTP(S) server URL without a path, query or credentials.',
      );
    }
    if (uri.port < 1 || uri.port > 65535) {
      throw const FormatException('Server port must be between 1 and 65535.');
    }
    if (RegExp(r'^\d+\.\d+\.\d+\.\d+$').hasMatch(uri.host) &&
        uri.host.split('.').any((part) => int.parse(part) > 255)) {
      throw const FormatException(
        'Enter a valid IPv4 address, such as 192.168.1.6.',
      );
    }
    if (uri.scheme == 'http' && !allowHttp) {
      throw const FormatException(
        'This build requires HTTPS. Use an HTTPS server URL.',
      );
    }
    return uri.origin;
  }
}
