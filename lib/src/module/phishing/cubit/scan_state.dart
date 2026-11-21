import '../domain/entity/prediction_result.dart';

enum ScanPhase {
  initial,
  validating,
  submitting,
  queued,
  running,
  success,
  failure,
}

class ScanState {
  const ScanState({
    this.url = '',
    this.phase = ScanPhase.initial,
    this.scanId,
    this.result,
    this.error,
    this.notice,
  });
  final String url;
  ScanType get type => ScanType.full;
  final ScanPhase phase;
  final String? scanId;
  final PredictionResult? result;
  final String? error;
  final String? notice;
  bool get busy => [
    ScanPhase.validating,
    ScanPhase.submitting,
    ScanPhase.queued,
    ScanPhase.running,
  ].contains(phase);
  ScanState copyWith({
    String? url,
    ScanPhase? phase,
    String? scanId,
    PredictionResult? result,
    String? error,
    String? notice,
  }) => ScanState(
    url: url ?? this.url,
    phase: phase ?? this.phase,
    scanId: scanId ?? this.scanId,
    result: result,
    error: error,
    notice: notice,
  );
}
