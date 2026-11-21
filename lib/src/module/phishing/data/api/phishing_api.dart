import 'package:dio/dio.dart';
import '../model/json_reader.dart';

class PhishingApi {
  const PhishingApi(this.dio);
  final Dio dio;
  Future<Map<String, dynamic>> predict(String url) async => JsonReader.object(
    (await dio.post<Object?>('/api/v1/predict', data: {'url': url})).data,
  );
  Future<Map<String, dynamic>> start(String url) async => JsonReader.object(
    (await dio.post<Object?>('/api/v1/scans', data: {'url': url})).data,
  );
  Future<Map<String, dynamic>> status(String id) async => JsonReader.object(
    (await dio.get<Object?>('/api/v1/scans/${Uri.encodeComponent(id)}')).data,
  );
  Future<Map<String, dynamic>> health() async =>
      JsonReader.object((await dio.get<Object?>('/health')).data);
  Future<Map<String, dynamic>> model() async =>
      JsonReader.object((await dio.get<Object?>('/api/v1/model')).data);
}
