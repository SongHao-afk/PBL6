import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pbl6/src/core/network/network_interceptor.dart';
import 'package:flutter_pbl6/src/module/phishing/data/api/phishing_api.dart';
import 'package:flutter_pbl6/src/module/phishing/data/datasource/phishing_remote_data_source.dart';
import 'package:flutter_pbl6/src/module/phishing/data/repository/phishing_repository_impl.dart';
import 'package:flutter_pbl6/src/module/phishing/cubit/server_status_cubit.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/entity/scan_failure.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/entity/server_status.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/usecase/scan_usecases.dart';
import 'fixtures.dart';

void main() {
  test(
    'repository uses exact methods, paths, body and optional API key',
    () async {
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      dio.interceptors.add(NetworkInterceptor('test-only'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            final Object data;
            if (options.path == '/health') {
              data = {
                'status': 'ok',
                'model_loaded': true,
                'browser_enabled': true,
                'queue': {'active': 1, 'capacity': 8},
              };
            } else if (options.path == '/api/v1/model') {
              data = {
                'ready': true,
                'architecture': 'U-PIG',
                'device': 'cpu',
                'epoch': 8,
                'labels': ['BENIGN', 'PHISHING'],
                'thresholds': {'url': .5},
              };
            } else if (options.path == '/api/v1/predict') {
              data = predictionJson();
            } else {
              data = jobJson(options.method == 'POST' ? 'queued' : 'completed');
            }
            handler.resolve(
              Response(
                requestOptions: options,
                data: data,
                statusCode: options.path == '/api/v1/scans' ? 202 : 200,
              ),
            );
          },
        ),
      );
      final repo = PhishingRepositoryImpl(
        PhishingRemoteDataSource(PhishingApi(dio)),
      );
      expect((await repo.predict('https://example.com')).probability, .12);
      final job = await repo.start('https://example.com');
      expect(job.result, isNull);
      expect((await repo.status(job.id)).result, isNotNull);
      expect((await repo.health()).active, 1);
      expect((await repo.model()).epoch, 8);
      expect(requests.map((e) => '${e.method} ${e.path}'), [
        'POST /api/v1/predict',
        'POST /api/v1/scans',
        'GET /api/v1/scans/${job.id}',
        'GET /health',
        'GET /api/v1/model',
      ]);
      expect(requests.first.data, {'url': 'https://example.com'});
      // Full Scans also ask for the XAI and the Vietnamese explanation.
      expect(requests[1].data, {'url': 'https://example.com', 'explain': true});
      expect(
        requests.every((e) => e.headers['X-API-Key'] == 'test-only'),
        isTrue,
      );
      dio.close();
    },
  );
  test('server online but model unavailable differs from offline', () async {
    var online = true;
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (!online) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
            );
            return;
          }
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': 'model_unavailable',
                'model_loaded': false,
                'browser_enabled': false,
                'model_error': 'Missing checkpoint',
                'queue': {'active': 0, 'capacity': 8},
              },
            ),
          );
        },
      ),
    );
    final repo = PhishingRepositoryImpl(
      PhishingRemoteDataSource(PhishingApi(dio)),
    );
    final cubit = ServerStatusCubit(
      CheckServerHealthUseCase(repo),
      GetModelInfoUseCase(repo),
    );
    await cubit.refresh();
    expect(cubit.state.connection, ServerConnection.unavailable);
    expect(cubit.state.health!.modelError, 'Missing checkpoint');
    online = false;
    await cubit.refresh();
    expect(cubit.state.connection, ServerConnection.offline);
    await cubit.close();
    dio.close();
  });
  test(
    'malformed response becomes typed failure rather than false result',
    () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) => h.resolve(
            Response(
              requestOptions: o,
              statusCode: 200,
              data: {'prediction': 'BENIGN'},
            ),
          ),
        ),
      );
      final repo = PhishingRepositoryImpl(
        PhishingRemoteDataSource(PhishingApi(dio)),
      );
      await expectLater(
        repo.predict('https://example.com'),
        throwsA(
          isA<ScanFailure>().having(
            (e) => e.kind,
            'kind',
            FailureKind.malformed,
          ),
        ),
      );
      dio.close();
    },
  );
}
