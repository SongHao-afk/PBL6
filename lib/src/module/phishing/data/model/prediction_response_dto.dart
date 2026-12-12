import '../../domain/entity/prediction_result.dart';
import 'json_reader.dart';
import 'brand_analysis_dto.dart';

class PredictionResponseDto {
  const PredictionResponseDto(this._value);
  final PredictionResult _value;
  factory PredictionResponseDto.fromJson(Map<String, dynamic> json) {
    final features = JsonReader.object(json['features_used']);
    return PredictionResponseDto(
      PredictionResult(
        url: JsonReader.string(json['url']),
        label: PredictionLabel.parse(json['prediction']),
        probability: JsonReader.probability(json['phishing_probability']),
        threshold: JsonReader.probability(json['threshold']),
        mode: AnalysisMode.parse(json['mode']),
        features: UsedFeatures(
          url: JsonReader.boolean(features['url']),
          html: JsonReader.boolean(features['html']),
          screenshot: JsonReader.boolean(features['screenshot']),
        ),
        elapsedMs: JsonReader.integer(json['elapsed_ms']),
        finalUrl: JsonReader.optionalString(json['final_url']),
        httpStatus: json['http_status'] == null
            ? null
            : JsonReader.integer(json['http_status']),
        htmlStatus: JsonReader.optionalString(json['html_status']) ?? 'UNKNOWN',
        screenshotStatus:
            JsonReader.optionalString(json['screenshot_status']) ?? 'UNKNOWN',
        crawlAttempts: JsonReader.integer(json['crawl_attempts'] ?? 0),
        warning: JsonReader.optionalString(json['warning']),
        brandAnalysis: BrandAnalysisDto.parse(json['brand_analysis']),
      ),
    );
  }
  PredictionResult toEntity() => _value;
  Map<String, dynamic> toJson() => {
    'url': _value.url,
    'prediction': _value.label.wire,
    'phishing_probability': _value.probability,
    'threshold': _value.threshold,
    'mode': _value.mode.wire,
    'features_used': {
      'url': _value.features.url,
      'html': _value.features.html,
      'screenshot': _value.features.screenshot,
    },
    'elapsed_ms': _value.elapsedMs,
    'final_url': _value.finalUrl,
    'http_status': _value.httpStatus,
    'html_status': _value.htmlStatus,
    'screenshot_status': _value.screenshotStatus,
    'crawl_attempts': _value.crawlAttempts,
    'warning': _value.warning,
    'brand_analysis': BrandAnalysisDto.toJson(_value.brandAnalysis),
  };
}
