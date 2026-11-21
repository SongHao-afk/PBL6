import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pbl6/src/common/utils/url_validator.dart';
import 'package:flutter_pbl6/src/module/phishing/data/model/prediction_response_dto.dart';
import 'package:flutter_pbl6/src/module/phishing/data/model/scan_job_dto.dart';
import 'package:flutter_pbl6/src/module/phishing/domain/entity/prediction_result.dart';
import 'fixtures.dart';

void main() {
  test('URL normalization trims and supplies HTTPS', () {
    expect(
      UrlValidator.normalize(' example.com/a?q=1 '),
      'https://example.com/a?q=1',
    );
    expect(UrlValidator.normalize('http://example.com'), 'http://example.com');
  });
  test('rejects malformed, non HTTP, credentials and overlong input', () {
    for (final value in [
      '',
      'ftp://a.com',
      'javascript:alert(1)',
      'https://',
      'https://a b.com',
      'https://user:pass@a.com',
      'https://a.com/%zz',
      'x' * 2049,
    ]) {
      expect(
        () => UrlValidator.normalize(value),
        throwsFormatException,
        reason: value,
      );
    }
  });
  test('prediction maps exact fields and tolerates absent optional values', () {
    final dto = PredictionResponseDto.fromJson(predictionJson());
    final result = dto.toEntity();
    expect(result.label, PredictionLabel.benign);
    expect(result.mode, AnalysisMode.url);
    expect(result.probability, .12);
    expect(result.threshold, .5);
    expect(result.finalUrl, isNull);
    expect(
      PredictionResponseDto.fromJson(dto.toJson()).toEntity().elapsedMs,
      50,
    );
  });
  test('unknown label/mode and invalid probability never become benign', () {
    for (final patch in [
      {'prediction': 'UNKNOWN'},
      {'mode': 'other'},
      {'phishing_probability': 2},
      {'threshold': -1},
      {'features_used': <String, dynamic>{}},
    ]) {
      expect(
        () => PredictionResponseDto.fromJson({...predictionJson(), ...patch}),
        throwsFormatException,
      );
    }
  });
  test('queued scan is not a result and dates may be null', () {
    final job = ScanJobDto.fromJson(jobJson('queued')).toEntity();
    expect(job.result, isNull);
    expect(job.startedAt, isNull);
  });
  test('unknown job status fails', () {
    expect(
      () => ScanJobDto.fromJson(jobJson('unknown')),
      throwsFormatException,
    );
  });
}
