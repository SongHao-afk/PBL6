import 'dart:typed_data';
import '../entity/prediction_result.dart';
import '../entity/scan_explanation.dart';
import '../entity/scan_job.dart';
import '../entity/server_status.dart';
import '../repository/phishing_repository.dart';

class PredictUrlUseCase {
  const PredictUrlUseCase(this.repository);
  final PhishingRepository repository;
  Future<PredictionResult> call(String url) => repository.predict(url);
}

class StartScanUseCase {
  const StartScanUseCase(this.repository);
  final PhishingRepository repository;
  Future<ScanJob> call(String url) => repository.start(url);
}

class GetScanStatusUseCase {
  const GetScanStatusUseCase(this.repository);
  final PhishingRepository repository;
  Future<ScanJob> call(String id) => repository.status(id);
}

class GetScanScreenshotUseCase {
  const GetScanScreenshotUseCase(this.repository);
  final PhishingRepository repository;
  Future<Uint8List> call(String path) => repository.screenshot(path);
}

class GetScanExplanationUseCase {
  const GetScanExplanationUseCase(this.repository);
  final PhishingRepository repository;
  Future<ScanExplanation> call(String path) => repository.explanation(path);
}

class CheckServerHealthUseCase {
  const CheckServerHealthUseCase(this.repository);
  final PhishingRepository repository;
  Future<ServerStatus> call() => repository.health();
}

class GetModelInfoUseCase {
  const GetModelInfoUseCase(this.repository);
  final PhishingRepository repository;
  Future<ModelInfo> call() => repository.model();
}
