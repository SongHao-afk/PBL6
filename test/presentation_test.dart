import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pbl6/src/common/theme/app_theme.dart';
import 'package:flutter_pbl6/src/module/phishing/cubit/scan_cubit.dart';
import 'package:flutter_pbl6/src/module/phishing/cubit/history_cubit.dart';
import 'package:flutter_pbl6/src/module/phishing/cubit/server_status_cubit.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/entity/prediction_result.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/entity/scan_failure.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/usecase/history_usecases.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/usecase/scan_usecases.dart';
import 'package:flutter_pbl6/src/module/phishing/presentation/pages/phishing_home_page.dart';
import 'package:flutter_pbl6/src/module/phishing/presentation/pages/scan_history_page.dart';
import 'package:flutter_pbl6/src/module/phishing/presentation/pages/scan_result_page.dart';
import 'scan_cubit_test.dart' show TestApi, TestHistory, makeScan;

void main() {
  late TestApi api;
  late TestHistory history;
  late ScanCubit scan;
  late HistoryCubit historyCubit;
  late ServerStatusCubit server;
  setUp(() {
    api = TestApi();
    history = TestHistory();
    scan = makeScan(api, history);
    historyCubit = HistoryCubit(
      GetScanHistoryUseCase(history),
      DeleteScanHistoryUseCase(history),
    );
    server = ServerStatusCubit(
      CheckServerHealthUseCase(api),
      GetModelInfoUseCase(api),
    );
  });
  tearDown(() async {
    await scan.close();
    await historyCubit.close();
    await server.close();
  });
  Widget host(Widget child) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: scan),
      BlocProvider.value(value: historyCubit),
      BlocProvider.value(value: server),
    ],
    child: MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(body: child),
    ),
  );
  testWidgets('Scan Again from a saved result selects the scanner', (
    tester,
  ) async {
    var selectedScanner = false;
    scan.changeUrl('example.com');
    await tester.runAsync(scan.submit);
    await historyCubit.load();
    await tester.pumpWidget(
      host(ScanHistoryPage(onScan: () => selectedScanner = true)),
    );
    await tester.tap(find.text('https://example.com/'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Scan Again'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan Again'));
    await tester.pumpAndSettle();
    expect(selectedScanner, isTrue);
  });
  testWidgets('home accepts URL and exposes only full website scanning', (
    tester,
  ) async {
    await tester.pumpWidget(host(const PhishingHomePage()));
    expect(find.text('Check a website'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'example.com');
    expect(find.text('Quick Scan'), findsNothing);
    expect(find.text('ANALYSIS MODE'), findsNothing);
    expect(find.text('Full website scan'), findsOneWidget);
    expect(scan.state.type, ScanType.full);
    expect(scan.state.url, 'example.com');
  });
  testWidgets('busy state is indeterminate and error is actionable', (
    tester,
  ) async {
    await tester.pumpWidget(host(const PhishingHomePage()));
    await tester.enterText(find.byType(TextField), 'example.com');
    api.pending = Completer();
    final pending = scan.submit();
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byType(LinearProgressIndicator),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    scan.stop();
    api.pending!.completeError(
      const ScanFailure(FailureKind.network, 'Server offline'),
    );
    await pending;
    api.pending = null;
    api.postFailure = const ScanFailure(FailureKind.network, 'Server offline');
    await tester.runAsync(scan.submit);
    await tester.pump();
    expect(find.text('Server offline'), findsOneWidget);
  });
  testWidgets('result displays actual probability and full scan fallback', (
    tester,
  ) async {
    scan.changeUrl('example.com');
    await tester.runAsync(scan.submit);
    await tester.pumpWidget(
      host(ScanResultPage(result: scan.state.result!, type: ScanType.full)),
    );
    expect(find.text('BENIGN'), findsOneWidget);
    expect(find.text('12.00%'), findsOneWidget);
    expect(find.textContaining('50.00%'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('URL-only fallback'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('URL-only fallback'), findsOneWidget);
  });
  testWidgets('history empty state, real saved row and search', (tester) async {
    await historyCubit.load();
    await tester.pumpWidget(host(ScanHistoryPage(onScan: () {})));
    expect(find.text('Your scans start here'), findsOneWidget);
    scan.changeUrl('example.com');
    await tester.runAsync(scan.submit);
    await historyCubit.load();
    await tester.pump();
    expect(find.text('https://example.com/'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'no-match.org');
    await tester.pump();
    expect(find.text('No matching scans'), findsOneWidget);
  });
}
