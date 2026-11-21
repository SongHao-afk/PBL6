import 'prediction_result.dart';

enum JobStatus {
  queued,
  running,
  completed,
  failed;

  static JobStatus parse(Object? value) => values.firstWhere(
    (e) => e.name == value,
    orElse: () => throw const FormatException('Unknown scan job status.'),
  );
}

class ScanJob {
  const ScanJob({
    required this.id,
    required this.url,
    required this.status,
    this.createdAt,
    this.startedAt,
    this.completedAt,
    this.result,
    this.error,
  });
  final String id;
  final String url;
  final JobStatus status;
  final DateTime? createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final PredictionResult? result;
  final String? error;
}
