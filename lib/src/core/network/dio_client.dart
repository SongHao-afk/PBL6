import 'package:dio/dio.dart';
import '../config/app_config.dart';
import 'network_interceptor.dart';

Dio createDio(String baseUrl) => Dio(
  BaseOptions(
    baseUrl: AppConfig.validateBaseUrl(baseUrl),
    followRedirects: false,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 45),
    sendTimeout: const Duration(seconds: 15),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  ),
)..interceptors.add(NetworkInterceptor(AppConfig.apiKey));
