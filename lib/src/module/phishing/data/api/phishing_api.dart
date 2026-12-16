import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../model/json_reader.dart';

class PhishingApi {
  const PhishingApi(this.dio);
  final Dio dio;
  Future<Map<String, dynamic>> predict(String url) async => JsonReader.object(
    (await dio.post<Object?>('/api/v1/predict', data: {'url': url})).data,
  );
  /// `explain: true` also asks for the XAI and, when the server has a RAG service, a Vietnamese
  /// explanation prepared after the scan (result.explanation_url).
  Future<Map<String, dynamic>> start(String url) async => JsonReader.object(
    (await dio.post<Object?>(
      '/api/v1/scans',
      data: {'url': url, 'explain': true},
    )).data,
  );
  Future<Map<String, dynamic>> explanation(String path) async =>
      JsonReader.object((await dio.get<Object?>(path)).data);
  Future<Map<String, dynamic>> status(String id) async => JsonReader.object(
    (await dio.get<Object?>('/api/v1/scans/${Uri.encodeComponent(id)}')).data,
  );
  Future<Uint8List> screenshot(String path) async {
    final response = await dio.get<List<int>>(
      path,
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'Accept': 'image/jpeg'},
      ),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw const FormatException('Empty screenshot.');
    }
    return Uint8List.fromList(data);
  }

  Future<Map<String, dynamic>> health() async =>
      JsonReader.object((await dio.get<Object?>('/health')).data);
  Future<Map<String, dynamic>> model() async =>
      JsonReader.object((await dio.get<Object?>('/api/v1/model')).data);
}
