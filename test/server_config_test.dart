import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_pbl6/src/core/config/app_config.dart';
import 'package:flutter_pbl6/src/core/config/settings_cubit.dart';
import 'package:flutter_pbl6/src/core/di/injection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    dotenv.loadFromString(
      envString:
          'APP_API_BASE_URL=http://192.168.1.50:8000\nAPP_API_PORT=8000\nAPP_ALLOW_HTTP=true',
    );
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() async {
    await locator.reset();
    dotenv.clean();
  });

  test('reads backend default from env', () {
    expect(AppConfig.baseUrl, 'http://192.168.1.50:8000');
  });
  test('accepts bare LAN IP, IP with port, and hosted HTTPS URL', () {
    expect(
      AppConfig.normalizeServerUrl(' 192.168.1.25 '),
      'http://192.168.1.25:8000',
    );
    expect(
      AppConfig.normalizeServerUrl('192.168.1.25:9000'),
      'http://192.168.1.25:9000',
    );
    expect(
      AppConfig.normalizeServerUrl('http://192.168.1.25:9000/'),
      'http://192.168.1.25:9000',
    );
    expect(
      AppConfig.normalizeServerUrl('https://api.example.org'),
      'https://api.example.org',
    );
    expect(
      AppConfig.normalizeServerUrl('api.example.org'),
      'https://api.example.org',
    );
  });
  test(
    'rejects credentials, paths, malformed IP, invalid port and unsupported scheme',
    () {
      for (final value in [
        '',
        'ftp://example.org',
        'http://user:pass@host.com',
        'http://host.com/path',
        'http://host.com?query=1',
        'http://host.com#fragment',
        'http://bad host',
        '192.168.1.999',
        '192.168.1.1:99999',
      ]) {
        expect(
          () => AppConfig.normalizeServerUrl(value),
          throwsFormatException,
          reason: value,
        );
      }
    },
  );
  test('HTTPS-only environment rejects HTTP even in debug', () {
    dotenv.loadFromString(
      envString:
          'APP_API_BASE_URL=https://api.example.org\nAPP_ALLOW_HTTP=false',
    );
    expect(
      () => AppConfig.validateBaseUrl('http://192.168.1.1:8000'),
      throwsFormatException,
    );
    expect(
      AppConfig.validateBaseUrl('https://api.example.org'),
      'https://api.example.org',
    );
  });
  test(
    'saved IP updates Dio, survives restart and overrides env; reset restores env',
    () async {
      await configureDependencies();
      final settings = locator<SettingsCubit>();
      await settings.setServerUrl('192.168.1.25');
      expect(settings.state.error, isNull);
      expect(settings.state.baseUrl, 'http://192.168.1.25:8000');
      expect(locator<Dio>().options.baseUrl, settings.state.baseUrl);
      await settings.close();
      await locator.reset();
      await configureDependencies();
      expect(locator<Dio>().options.baseUrl, 'http://192.168.1.25:8000');
      final restarted = locator<SettingsCubit>();
      await restarted.resetServer();
      expect(restarted.state.baseUrl, 'http://192.168.1.50:8000');
      expect(
        (await SharedPreferences.getInstance()).getString('upig.server'),
        isNull,
      );
      await restarted.close();
    },
  );
  test(
    'invalid saved server falls back to env without blocking startup',
    () async {
      SharedPreferences.setMockInitialValues({
        'upig.server': 'ftp://invalid.example.org',
      });
      await configureDependencies();
      expect(locator<Dio>().options.baseUrl, 'http://192.168.1.50:8000');
    },
  );
}
