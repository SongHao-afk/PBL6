import '../entity/prediction_result.dart';
import '../entity/scan_job.dart';
import '../entity/server_status.dart';

abstract interface class PhishingRepository {
  Future<PredictionResult> predict(String url);
  Future<ScanJob> start(String url);
  Future<ScanJob> status(String id);
  Future<ServerStatus> health();
  Future<ModelInfo> model();
}
