import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_pbl6/src/core/app/app.dart';
import 'package:flutter_pbl6/src/core/di/injection.dart';
import 'package:flutter_pbl6/src/core/config/settings_cubit.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/repository/phishing_repository.dart';
import 'scan_cubit_test.dart' show TestApi;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
    await locator.unregister<PhishingRepository>();
    locator.registerSingleton<PhishingRepository>(TestApi());
  });
  tearDown(() => locator.reset());
  testWidgets(
    'scanner settings shortcut opens editable server IP and saves it',
    (tester) async {
      await tester.pumpWidget(const UPigApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Server settings'));
      await tester.pumpAndSettle();
      final input = find.byKey(const ValueKey('server-address-input'));
      expect(input, findsOneWidget);
      await tester.ensureVisible(input);
      await tester.pumpAndSettle();
      await tester.enterText(input, '192.168.1.33');
      final save = find.text('Save & connect');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        (await SharedPreferences.getInstance()).getString('upig.server'),
        'http://192.168.1.33:8000',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
  testWidgets('history and offstage tabs fit a short landscape viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(740, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const UPigApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).hitTestable());
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 130);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  test('settings persist theme and reject invalid server URLs', () async {
    final settings = locator<SettingsCubit>();
    await settings.setTheme(ThemeMode.light);
    expect(settings.state.theme, ThemeMode.light);
    expect(
      (await SharedPreferences.getInstance()).getString('upig.theme'),
      'light',
    );
    await settings.setServerUrl('ftp://example.com');
    expect(settings.state.error, isNotNull);
    await settings.setServerUrl('http://192.168.1.2:8000/');
    expect(settings.state.baseUrl, 'http://192.168.1.2:8000');
    await settings.close();
  });
  testWidgets('one app navigates scanner history and settings at phone width', (
    tester,
  ) async {
    tester.view.reset();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const UPigApp());
    await tester.pumpAndSettle();
    expect(find.text('Check a website'), findsOneWidget);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Your scans start here'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Server Connection'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
