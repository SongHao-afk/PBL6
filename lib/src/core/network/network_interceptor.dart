import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class NetworkInterceptor extends Interceptor {
  NetworkInterceptor(this.apiKey);
  final String apiKey;
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (apiKey.isNotEmpty) options.headers['X-API-Key'] = apiKey;
    // Never log URLs, headers, request/response bodies or exception text.
    if (kDebugMode) debugPrint('U-PIG API: ${options.method} request');
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('U-PIG API: ${err.response?.statusCode ?? err.type.name}');
    }
    handler.next(err);
  }
}
