import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../common/utils/url_validator.dart';
import '../domain/entity/prediction_result.dart';
import '../domain/entity/scan_failure.dart';
import '../domain/entity/scan_history_item.dart';
import '../domain/entity/scan_job.dart';
import '../domain/usecase/scan_usecases.dart';
import '../domain/usecase/history_usecases.dart';
import 'scan_state.dart';

class _Stopped implements Exception {
  const _Stopped();
}

class ScanCubit extends Cubit<ScanState> {
  ScanCubit({
    required StartScanUseCase start,
    required GetScanStatusUseCase status,
    required SaveScanHistoryUseCase save,
    this.pollInterval = const Duration(seconds: 2),
    this.totalTimeout = const Duration(minutes: 3),
  }) : _start = start,
       _status = status,
       _save = save,
       super(const ScanState());
  final StartScanUseCase _start;
  final GetScanStatusUseCase _status;
  final SaveScanHistoryUseCase _save;
  final Duration pollInterval;
  final Duration totalTimeout;
  Completer<void>? _stopped;
  int _generation = 0;
  bool _active(int run) => !isClosed && run == _generation;

  void changeUrl(String url) {
    if (!state.busy) emit(ScanState(url: url));
  }

  void stop() {
    _generation++;
    if (!(_stopped?.isCompleted ?? true)) _stopped!.complete();
    if (!isClosed) emit(ScanState(url: state.url));
  }

  void reset() => stop();
  Future<void> retry() => submit();

  Future<void> submit() async {
    if (isClosed || state.busy) return;
    final run = ++_generation;
    final cancelled = Completer<void>();
    _stopped = cancelled;
    final clock = Stopwatch()..start();
    final type = state.type;
    emit(state.copyWith(phase: ScanPhase.validating));

    Future<T> request<T>(Future<T> future) {
      final remaining = totalTimeout - clock.elapsed;
      if (remaining <= Duration.zero) {
        throw const ScanFailure(
          FailureKind.timeout,
          'The scan timed out. The server job may still finish.',
        );
      }
      return Future.any<T>([
        future,
        cancelled.future.then<T>((_) => throw const _Stopped()),
      ]).timeout(
        remaining,
        onTimeout: () => throw const ScanFailure(
          FailureKind.timeout,
          'The scan timed out. The server job may still finish.',
        ),
      );
    }

    try {
      final url = UrlValidator.normalize(state.url);
      emit(state.copyWith(url: url, phase: ScanPhase.submitting));
      PredictionResult result;
      var job = await request(_start(url));
      if (!_active(run)) return;
      var transientErrors = 0;
      while (true) {
        if (!_active(run)) return;
        if (job.status == JobStatus.failed) {
          throw ScanFailure(
            FailureKind.server,
            job.error ?? 'The server scan failed. Please retry.',
          );
        }
        if (job.status == JobStatus.completed) {
          if (job.result == null) {
            throw const ScanFailure(
              FailureKind.malformed,
              'The completed scan has no result.',
            );
          }
          result = job.result!;
          break;
        }
        emit(
          state.copyWith(
            phase: job.status == JobStatus.queued
                ? ScanPhase.queued
                : ScanPhase.running,
            scanId: job.id,
          ),
        );
        // Await both delay and GET: there is never a periodic timer or overlapping poll.
        while (true) {
          await request(Future<void>.delayed(pollInterval));
          if (!_active(run)) return;
          try {
            job = await request(_status(job.id));
            transientErrors = 0;
            break;
          } on ScanFailure catch (e) {
            if (!e.transient || transientErrors++ >= 3) rethrow;
            if (e.retryAfter != null) {
              await request(Future<void>.delayed(e.retryAfter!));
            }
          }
        }
      }
      if (!_active(run)) return;
      String? notice;
      try {
        await _save(
          ScanHistoryItem(
            id: '${DateTime.now().microsecondsSinceEpoch}-$run',
            result: result,
            type: type,
            date: DateTime.now(),
            scanId: state.scanId,
          ),
        );
      } catch (_) {
        notice =
            'Result received, but scan history could not be saved on this device.';
      }
      if (_active(run)) {
        emit(
          state.copyWith(
            phase: ScanPhase.success,
            result: result,
            notice: notice,
          ),
        );
      }
    } on _Stopped {
      /* Only local observation stopped; the server job is unchanged. */
    } on FormatException catch (e) {
      if (_active(run)) {
        emit(state.copyWith(phase: ScanPhase.failure, error: e.message));
      }
    } on ScanFailure catch (e) {
      if (_active(run)) {
        emit(state.copyWith(phase: ScanPhase.failure, error: e.message));
      }
    } catch (_) {
      if (_active(run)) {
        emit(
          state.copyWith(
            phase: ScanPhase.failure,
            error: 'Unable to complete the scan. Please try again.',
          ),
        );
      }
    } finally {
      clock.stop();
    }
  }

  @override
  Future<void> close() {
    _generation++;
    if (!(_stopped?.isCompleted ?? true)) _stopped!.complete();
    return super.close();
  }
}
