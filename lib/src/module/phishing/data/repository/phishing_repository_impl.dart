import 'dart:typed_data';
import '../../domain/entity/prediction_result.dart';
import '../../domain/entity/scan_explanation.dart';
import '../../domain/entity/scan_job.dart';
import '../../domain/entity/server_status.dart';
import '../../domain/repository/phishing_repository.dart';
import '../datasource/phishing_remote_data_source.dart';

class PhishingRepositoryImpl implements PhishingRepository {
  const PhishingRepositoryImpl(this.remote);
  final PhishingRemoteDataSource remote;
  @override
  Future<PredictionResult> predict(String url) async =>
      (await remote.predict(url)).toEntity();
  @override
  Future<ScanJob> start(String url) async =>
      (await remote.start(url)).toEntity();
  @override
  Future<ScanJob> status(String id) async =>
      (await remote.status(id)).toEntity();
  @override
  Future<Uint8List> screenshot(String path) => remote.screenshot(path);
  @override
  Future<ScanExplanation> explanation(String path) => remote.explanation(path);
  @override
  Future<ServerStatus> health() async => (await remote.health()).toEntity();
  @override
  Future<ModelInfo> model() async => (await remote.model()).toEntity();
}
