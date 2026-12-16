import 'brand_analysis.dart';

enum PredictionLabel {
  phishing('PHISHING'),
  benign('BENIGN');

  const PredictionLabel(this.wire);
  final String wire;
  static PredictionLabel parse(Object? value) => values.firstWhere(
    (e) => e.wire == value,
    orElse: () => throw const FormatException('Unknown prediction label.'),
  );
}

enum AnalysisMode {
  url('url'),
  urlHtml('url_html'),
  urlImage('url_image'),
  full('full');

  const AnalysisMode(this.wire);
  final String wire;
  static AnalysisMode parse(Object? value) => values.firstWhere(
    (e) => e.wire == value,
    orElse: () => throw const FormatException('Unknown analysis mode.'),
  );
}

enum ScanType { quick, full }

class UsedFeatures {
  const UsedFeatures({
    required this.url,
    required this.html,
    required this.screenshot,
  });
  final bool url;
  final bool html;
  final bool screenshot;
}

/// U-PIG v6 only: how far the screenshot moved the URL+HTML decision.
class ScreenshotEffect {
  const ScreenshotEffect({
    required this.adjustmentLogit,
    required this.capLogit,
    required this.changedLabel,
    required this.imageOnlyProbability,
    this.imageOnlyThreshold,
  });

  /// Logit added by the screenshot, always within +-capLogit.
  final double adjustmentLogit;

  /// 0 means the screenshot cannot change the decision.
  final double capLogit;
  final bool changedLabel;

  /// The screenshot CNN's own opinion. Shown for explanation; not added to the decision.
  final double imageOnlyProbability;
  final double? imageOnlyThreshold;
}

class PredictionResult {
  const PredictionResult({
    required this.url,
    required this.label,
    required this.probability,
    required this.threshold,
    required this.mode,
    required this.features,
    required this.elapsedMs,
    this.finalUrl,
    this.httpStatus,
    this.htmlStatus = 'UNKNOWN',
    this.screenshotStatus = 'UNKNOWN',
    this.crawlAttempts = 0,
    this.warning,
    this.brandAnalysis,
    this.textProbability,
    this.textThreshold,
    this.screenshotEffect,
    this.screenshotUrl,
    this.explanationUrl,
  });
  final String url;
  final PredictionLabel label;
  final double probability;
  final double threshold;
  final AnalysisMode mode;
  final UsedFeatures features;
  final int elapsedMs;
  final String? finalUrl;
  final int? httpStatus;
  final String htmlStatus;
  final String screenshotStatus;
  final int crawlAttempts;
  final String? warning;
  final BrandAnalysis? brandAnalysis;

  /// U-PIG v6 only: probability from URL (+HTML) alone, and its threshold.
  final double? textProbability;
  final double? textThreshold;
  final ScreenshotEffect? screenshotEffect;

  /// Server path of the screenshot captured during a Full Scan, e.g.
  /// `/api/v1/scans/<id>/screenshot`. The server keeps it for about an hour.
  final String? screenshotUrl;

  /// Server path of the Vietnamese explanation, e.g. `/api/v1/scans/<id>/explanation`. Present when
  /// the scan asked for it and the server has a RAG service; ready about 30-60 s after the scan.
  final String? explanationUrl;
}
