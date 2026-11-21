enum FailureKind {
  authentication,
  notFound,
  validation,
  queueFull,
  unavailable,
  server,
  timeout,
  network,
  malformed,
  storage,
  unknown,
}

class ScanFailure implements Exception {
  const ScanFailure(this.kind, this.message, {this.retryAfter});
  final FailureKind kind;
  final String message;
  final Duration? retryAfter;
  bool get transient => [
    FailureKind.timeout,
    FailureKind.network,
    FailureKind.server,
    FailureKind.queueFull,
  ].contains(kind);
  @override
  String toString() => message;
}
