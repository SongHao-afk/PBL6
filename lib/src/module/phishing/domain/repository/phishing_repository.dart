import 'dart:typed_data';
import '../entity/prediction_result.dart';
import '../entity/scan_explanation.dart';
import '../entity/scan_job.dart';
import '../entity/server_status.dart';

abstract interface class PhishingRepository {
  Future<PredictionResult> predict(String url);
  Future<ScanJob> start(String url);
  Future<ScanJob> status(String id);

  /// JPEG captured by the server during a Full Scan (PredictionResult.screenshotUrl).
  Future<Uint8List> screenshot(String path);

  /// Explanation of a Full Scan (PredictionResult.explanationUrl); poll while it is pending.
  Future<ScanExplanation> explanation(String path);
  Future<ServerStatus> health();
  Future<ModelInfo> model();
}
