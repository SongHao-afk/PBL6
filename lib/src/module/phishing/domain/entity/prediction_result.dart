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
}
