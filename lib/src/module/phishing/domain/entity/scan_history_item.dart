import 'prediction_result.dart';

class ScanHistoryItem {
  const ScanHistoryItem({
    required this.id,
    required this.result,
    required this.type,
    required this.date,
    this.scanId,
  });
  final String id;
  final PredictionResult result;
  String get url => result.url;
  final ScanType type;
  final DateTime date;
  final String? scanId;
}
