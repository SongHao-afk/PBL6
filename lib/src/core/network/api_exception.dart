import 'dart:async';
import 'package:http_parser/http_parser.dart' show parseHttpDate;
import 'package:dio/dio.dart';
import '../../module/phishing/domain/entity/scan_failure.dart';

abstract final class ApiException {
  static ScanFailure map(Object error) {
    if (error is ScanFailure) return error;
    if (error is TimeoutException) {
      return const ScanFailure(
        FailureKind.timeout,
        'The scan timed out. Check the connection and try again.',
      );
    }
    if (error is FormatException || error is TypeError) {
      return const ScanFailure(
        FailureKind.malformed,
        'The server returned an invalid response. Check API compatibility.',
      );
    }
    if (error is DioException) {
      final code = error.response?.statusCode;
      switch (code) {
        case 401:
          return const ScanFailure(
            FailureKind.authentication,
            'The service could not authenticate this request. Check the app configuration and try again.',
          );
        case 404:
          return const ScanFailure(
            FailureKind.notFound,
            'This scan was not found or has expired. Start a new scan.',
          );
        case 422:
          return const ScanFailure(
            FailureKind.validation,
            'The server rejected this URL. Check its format; full scans require a public website.',
          );
        case 429:
          final delay = retryAfter(
            error.response?.headers.value('retry-after'),
          );
          return ScanFailure(
            FailureKind.queueFull,
            'The scan queue is full. ${delay == null ? 'Try again shortly.' : 'Try again in ${delay.inSeconds} seconds.'}',
            retryAfter: delay,
          );
        case 503:
          return const ScanFailure(
            FailureKind.unavailable,
            'Server online, but the U-PIG model is not ready. Try again after it loads.',
          );
      }
      if (code != null && code >= 500) {
        return const ScanFailure(
          FailureKind.server,
          'The server could not complete inference. Please try again later.',
        );
      }
      if ([
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
      ].contains(error.type)) {
        return const ScanFailure(
          FailureKind.timeout,
          'The server took too long to respond. Check your connection.',
        );
      }
      if (error.type == DioExceptionType.badResponse) {
        return const ScanFailure(
          FailureKind.server,
          'The API request was rejected. Check the server configuration.',
        );
      }
      return const ScanFailure(
        FailureKind.network,
        'Cannot connect to the server. Check the server address, network and API availability.',
      );
    }
    return const ScanFailure(
      FailureKind.unknown,
      'Something went wrong. Please try again.',
    );
  }

  static Duration? retryAfter(String? value) {
    if (value == null) return null;
    final seconds = int.tryParse(value);
    if (seconds != null) return Duration(seconds: seconds.clamp(0, 3600));
    try {
      return Duration(
        seconds: parseHttpDate(
          value,
        ).difference(DateTime.now().toUtc()).inSeconds.clamp(0, 3600),
      );
    } catch (_) {
      return null;
    }
  }
}
