import '../../domain/entity/scan_explanation.dart';

/// GET /api/v1/scans/{id}/explanation. Unknown or unsafe fields are dropped.
abstract final class ScanExplanationDto {
  static ScanExplanation fromJson(Map<String, dynamic> json) {
    final status = ExplanationStatus.parse(json['status']);
    final raw = json['explanation'];
    final body = raw is Map<String, dynamic> ? _body(raw) : null;
    if (status == ExplanationStatus.completed && body == null) {
      throw const FormatException('The explanation has no content.');
    }
    return ScanExplanation(
      status: status,
      body: body,
      error: _text(json['error']),
      reason: _text(json['reason']),
    );
  }

  static ExplanationBody? _body(Map<String, dynamic> json) {
    final headline = _text(json['headline']);
    final level = SuspicionLevel.values.asNameMap()[json['level']];
    if (headline == null || level == null) return null;
    return ExplanationBody(
      level: level,
      headline: headline,
      benign: switch (json['label']) {
        'BENIGN' => true,
        'PHISHING' => false,
        _ => null,
      },
      summary: _text(json['summary']),
      reasons: _signs(json['reasons']),
      facts: _signs(json['facts']),
      advice: _texts(json['advice']),
      ifHarmed: _text(json['if_harmed']),
      adviceSource: _source(json['advice_source']),
      technical: _technical(json['technical']),
      notes: _texts(json['notes']),
    );
  }

  static List<ExplanationSign> _signs(Object? value) {
    final signs = <ExplanationSign>[];
    for (final raw in _list(value)) {
      if (raw is! Map<String, dynamic>) continue;
      final title = _text(raw['title']);
      if (title == null) continue;
      signs.add(
        ExplanationSign(
          title: title,
          seen: _text(raw['seen']),
          why: _text(raw['why']),
          influence: _text(raw['influence']),
          source: _source(raw['source']),
        ),
      );
    }
    return signs;
  }

  static List<TechnicalLine> _technical(Object? value) {
    final lines = <TechnicalLine>[];
    for (final raw in _list(value)) {
      if (raw is! Map<String, dynamic>) continue;
      final label = _text(raw['label']);
      final text = _text(raw['value']);
      if (label != null && text != null) lines.add(TechnicalLine(label, text));
    }
    return lines;
  }

  static ExplanationSource? _source(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final url = webLink(value['url']);
    final text = _text(value['text']);
    final quote = _text(value['quote']);
    if (url == null || (text == null && quote == null)) return null;
    return ExplanationSource(
      title: _text(value['title']) ?? Uri.parse(url).host,
      url: url,
      text: text,
      quote: quote,
    );
  }

  static List<Object?> _list(Object? value) => value is List ? value : const [];

  static List<String> _texts(Object? value) =>
      _list(value).map(_text).whereType<String>().toList();

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  /// Only absolute http(s) links without user info are kept: they open in the browser.
  static String? webLink(Object? value) {
    final text = _text(value);
    final uri = text == null ? null : Uri.tryParse(text);
    if (uri == null ||
        !['https', 'http'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return text;
  }
}
