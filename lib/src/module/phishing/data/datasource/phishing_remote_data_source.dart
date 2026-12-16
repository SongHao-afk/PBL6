import 'dart:typed_data';
import '../../../../core/network/api_exception.dart';
import '../api/phishing_api.dart';
import '../model/prediction_response_dto.dart';
import '../model/scan_job_dto.dart';
import '../model/health_response_dto.dart';
import '../model/model_info_dto.dart';
import '../model/scan_explanation_dto.dart';
import '../../domain/entity/scan_explanation.dart';

class PhishingRemoteDataSource {
  const PhishingRemoteDataSource(this.api);
  final PhishingApi api;
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw ApiException.map(e);
    }
  }

  Future<PredictionResponseDto> predict(String url) => _guard(
    () async => PredictionResponseDto.fromJson(await api.predict(url)),
  );
  Future<ScanJobDto> start(String url) =>
      _guard(() async => ScanJobDto.fromJson(await api.start(url)));
  Future<ScanJobDto> status(String id) =>
      _guard(() async => ScanJobDto.fromJson(await api.status(id)));
  Future<Uint8List> screenshot(String path) =>
      _guard(() => api.screenshot(path));
  Future<ScanExplanation> explanation(String path) => _guard(
    () async => ScanExplanationDto.fromJson(await api.explanation(path)),
  );
  Future<HealthResponseDto> health() =>
      _guard(() async => HealthResponseDto.fromJson(await api.health()));
  Future<ModelInfoDto> model() =>
      _guard(() async => ModelInfoDto.fromJson(await api.model()));
}
