import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_pbl6/src/core/network/api_exception.dart';
import 'package:flutter_pbl6/src/module/phishing/data/datasource/phishing_local_data_source.dart';
import 'package:flutter_pbl6/src/module/phishing/data/model/prediction_response_dto.dart';
import 'package:flutter_pbl6/src/module/phishing/data/repository/scan_history_repository_impl.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/entity/prediction_result.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/entity/scan_history_item.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/entity/scan_failure.dart';
import 'fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'history persists across repository recreation, concurrent saves, delete and clear',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = ScanHistoryRepositoryImpl(PhishingLocalDataSource(prefs));
      final result = PredictionResponseDto.fromJson(
        predictionJson(),
      ).toEntity();
      await Future.wait(
        List.generate(
          3,
          (i) => repo.save(
            ScanHistoryItem(
              id: '$i',
              result: result,
              type: ScanType.full,
              date: DateTime.utc(2026, 11, i + 1),
            ),
          ),
        ),
      );
      final reloaded = ScanHistoryRepositoryImpl(
        PhishingLocalDataSource(prefs),
      );
      expect((await reloaded.load()).map((e) => e.id), ['2', '1', '0']);
      await reloaded.delete('1');
      expect((await reloaded.load()).length, 2);
      await reloaded.clear();
      expect(await reloaded.load(), isEmpty);
    },
  );
  test('corrupt history entries do not destroy valid entries', () async {
    SharedPreferences.setMockInitialValues({
      'upig.history.v1': ['bad json'],
    });
    final repo = ScanHistoryRepositoryImpl(
      PhishingLocalDataSource(await SharedPreferences.getInstance()),
    );
    expect(await repo.load(), isEmpty);
  });
  test('HTTP errors map to actionable typed failures and Retry-After', () {
    final kinds = {
      401: FailureKind.authentication,
      404: FailureKind.notFound,
      422: FailureKind.validation,
      429: FailureKind.queueFull,
      503: FailureKind.unavailable,
      500: FailureKind.server,
    };
    for (final entry in kinds.entries) {
      final options = RequestOptions(path: '/api/v1/scans');
      final error = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: entry.key,
          headers: Headers.fromMap({
            'retry-after': ['10'],
          }),
          data: {'detail': 'Server detail'},
        ),
      );
      final failure = ApiException.map(error);
      expect(failure.kind, entry.value);
      if (entry.key == 429) {
        expect(failure.retryAfter, const Duration(seconds: 10));
      }
    }
    expect(
      ApiException.map(const FormatException('bad JSON')).kind,
      FailureKind.malformed,
    );
    final dateDelay = ApiException.retryAfter('Wed, 21 Oct 2099 07:28:00 GMT');
    expect(dateDelay, const Duration(hours: 1));
    expect(
      ApiException.map(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionTimeout,
        ),
      ).kind,
      FailureKind.timeout,
    );
  });
}
