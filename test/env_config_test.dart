import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_pbl6/src/core/config/app_config.dart';
import 'package:flutter_pbl6/src/core/di/injection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    dotenv.loadFromString(
      envString:
          'APP_API_BASE_URL=http://103.157.205.235:1806\n'
          'APP_API_PORT=8000\nAPP_ALLOW_HTTP=true\nAPP_API_KEY=env-test-only',
    );
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() async {
    await locator.reset();
    dotenv.clean();
  });

  test('env origin preserves explicit port and supplies the API key', () {
    expect(AppConfig.baseUrl, 'http://103.157.205.235:1806');
    expect(AppConfig.apiKey, 'env-test-only');
  });

  test(
    'legacy saved IP cannot override env, including after restart',
    () async {
      SharedPreferences.setMockInitialValues({
        'upig.server': 'http://192.168.1.6:8000',
        'upig.theme': 'light',
      });
      await configureDependencies();
      expect(locator<Dio>().options.baseUrl, AppConfig.baseUrl);
      await locator.reset();
      await configureDependencies();
      expect(locator<Dio>().options.baseUrl, AppConfig.baseUrl);
      expect(
        (await SharedPreferences.getInstance()).getString('upig.theme'),
        'light',
      );
    },
  );

  test('scan request sends the key loaded from env', () async {
    await configureDependencies();
    RequestOptions? sent;
    locator<Dio>().interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          sent = o;
          h.resolve(
            Response(
              requestOptions: o,
              statusCode: 202,
              data: <String, dynamic>{},
            ),
          );
        },
      ),
    );
    await locator<Dio>().post(
      '/api/v1/scans',
      data: {'url': 'https://example.org'},
    );
    expect(sent!.uri.origin, 'http://103.157.205.235:1806');
    expect(sent!.headers['X-API-Key'], 'env-test-only');
  });

  test('an absent or empty API key omits the authentication header', () async {
    for (final keyLine in ['', '\nAPP_API_KEY=']) {
      dotenv.loadFromString(
        envString:
            'APP_API_BASE_URL=https://api.example.org\nAPP_ALLOW_HTTP=false$keyLine',
      );
      await configureDependencies();
      RequestOptions? sent;
      locator<Dio>().interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            sent = o;
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: 200,
                data: <String, dynamic>{},
              ),
            );
          },
        ),
      );
      await locator<Dio>().get('/health');
      expect(sent!.headers.containsKey('X-API-Key'), isFalse);
      await locator.reset();
    }
  });

  test('backend origin must be explicitly configured in env', () {
    for (final env in [
      'APP_ALLOW_HTTP=true',
      'APP_API_BASE_URL=\nAPP_ALLOW_HTTP=true',
    ]) {
      dotenv.loadFromString(envString: env);
      expect(() => AppConfig.baseUrl, throwsFormatException);
    }
  });

  test('rejects malformed origins and HTTP in HTTPS-only builds', () {
    for (final value in [
      'ftp://example.org',
      'http://user:pass@host.com',
      'http://host.com/path',
      'http://host.com?q=1',
      'http://host.com#x',
      'http://bad host',
      'http://192.168.1.999',
      'http://host.com:99999',
    ]) {
      expect(
        () => AppConfig.validateBaseUrl(value),
        throwsFormatException,
        reason: value,
      );
    }
    dotenv.loadFromString(
      envString:
          'APP_API_BASE_URL=https://api.example.org\nAPP_ALLOW_HTTP=false',
    );
    expect(
      () => AppConfig.validateBaseUrl('http://host.com'),
      throwsFormatException,
    );
    expect(AppConfig.baseUrl, 'https://api.example.org');
  });
}
