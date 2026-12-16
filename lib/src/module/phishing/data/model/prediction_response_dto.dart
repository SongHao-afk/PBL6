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
        textProbability: JsonReader.optionalProbability(
          json['text_probability'],
        ),
        textThreshold: JsonReader.optionalProbability(json['text_threshold']),
        screenshotEffect: _effect(json['screenshot_effect']),
        screenshotUrl: _screenshotPath(json['screenshot_url']),
        explanationUrl: _explanationPath(json['explanation_url']),
      ),
    );
  }

  static final _screenshotPattern = RegExp(
    r'^/api/v1/scans/[0-9a-f]{32}/screenshot$',
  );

  // Only a path on our own API is accepted; anything else is ignored.
  static String? _screenshotPath(Object? raw) {
    final path = JsonReader.optionalString(raw);
    return path != null && _screenshotPattern.hasMatch(path) ? path : null;
  }

  static final _explanationPattern = RegExp(
    r'^/api/v1/scans/[0-9a-f]{32}/explanation$',
  );

  static String? _explanationPath(Object? raw) {
    final path = raw is String ? raw : null;
    return path != null && _explanationPattern.hasMatch(path) ? path : null;
  }

  // Absent for U-PIG v5 servers and for older saved history entries.
  static ScreenshotEffect? _effect(Object? raw) {
    if (raw == null) return null;
    final json = JsonReader.object(raw);
    return ScreenshotEffect(
      adjustmentLogit: JsonReader.finite(json['adjustment_logit']),
      capLogit: JsonReader.finite(json['cap_logit']),
      changedLabel: JsonReader.boolean(json['changed_label']),
      imageOnlyProbability: JsonReader.probability(
        json['image_only_probability'],
      ),
      imageOnlyThreshold: JsonReader.optionalProbability(
        json['image_only_threshold'],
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
    if (_value.textProbability != null)
      'text_probability': _value.textProbability,
    if (_value.textThreshold != null) 'text_threshold': _value.textThreshold,
    if (_value.screenshotUrl != null) 'screenshot_url': _value.screenshotUrl,
    if (_value.explanationUrl != null) 'explanation_url': _value.explanationUrl,
    if (_value.screenshotEffect case final effect?)
      'screenshot_effect': {
        'adjustment_logit': effect.adjustmentLogit,
        'cap_logit': effect.capLogit,
        'changed_label': effect.changedLabel,
        'image_only_probability': effect.imageOnlyProbability,
        'image_only_threshold': effect.imageOnlyThreshold,
      },
  };
}
