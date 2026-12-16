/// Vietnamese explanation of a Full Scan (GET PredictionResult.explanationUrl).
/// The backend writes it from what the U-PIG model relied on, so it is readable right after the
/// scan; the RAG service then adds quotes from public documents. It never changes the decision.
enum ExplanationStatus {
  queued('queued'),
  running('running'),
  completed('completed'),
  failed('failed'),
  unavailable('unavailable');

  const ExplanationStatus(this.wire);
  final String wire;
  static ExplanationStatus parse(Object? value) => values.firstWhere(
    (e) => e.wire == value,
    orElse: () => throw const FormatException('Unknown explanation status.'),
  );
}

enum SuspicionLevel { high, medium, low }

/// One sentence of a public document that supports a sign.
class ExplanationSource {
  const ExplanationSource({
    required this.title,
    required this.url,
    this.text,
    this.quote,
  });
  final String title;
  final String url;

  /// Vietnamese sentence (a translation of [quote], or published figures).
  final String? text;

  /// Original sentence of the document.
  final String? quote;
}

/// One thing seen on the page, e.g. "asks for a password" or "moves you to Telegram".
class ExplanationSign {
  const ExplanationSign({
    required this.title,
    this.seen,
    this.why,
    this.influence,
    this.source,
  });
  final String title;

  /// The sentence, link or address part of the page that shows this sign.
  final String? seen;
  final String? why;

  /// `strong`, `medium` or `weak`: how much the model relied on it. Null: it did not.
  final String? influence;
  final ExplanationSource? source;
}

class TechnicalLine {
  const TechnicalLine(this.label, this.value);
  final String label;
  final String value;
}

class ExplanationBody {
  const ExplanationBody({
    required this.level,
    required this.headline,
    this.benign,
    this.summary,
    this.reasons = const [],
    this.facts = const [],
    this.advice = const [],
    this.ifHarmed,
    this.adviceSource,
    this.technical = const [],
    this.notes = const [],
  });
  final SuspicionLevel level;
  final String headline;

  /// The scan's own label: a BENIGN result from the address alone comes with
  /// a [SuspicionLevel.medium] caution, but its reasons still argue for BENIGN.
  final bool? benign;
  final String? summary;

  /// Signs the model relied on: removing them from the page lowers its confidence.
  final List<ExplanationSign> reasons;

  /// Other things the page shows; they did not drive the decision.
  final List<ExplanationSign> facts;
  final List<String> advice;

  /// What to do after already giving information or money.
  final String? ifHarmed;
  final ExplanationSource? adviceSource;
  final List<TechnicalLine> technical;
  final List<String> notes;
}

class ScanExplanation {
  const ScanExplanation({
    required this.status,
    this.body,
    this.error,
    this.reason,
  });
  final ExplanationStatus status;

  /// Present as soon as the scan is done, also while the sources are still being looked up.
  final ExplanationBody? body;
  final String? error;
  final String? reason;

  bool get pending =>
      status == ExplanationStatus.queued || status == ExplanationStatus.running;
}
