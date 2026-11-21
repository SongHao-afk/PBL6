import '../../domain/entity/scan_job.dart';
import 'json_reader.dart';
import 'prediction_response_dto.dart';

class ScanJobDto {
  const ScanJobDto(this._value);
  final ScanJob _value;
  factory ScanJobDto.fromJson(Map<String, dynamic> json) => ScanJobDto(
    ScanJob(
      id: JsonReader.string(json['scan_id']),
      url: JsonReader.string(json['url']),
      status: JobStatus.parse(json['status']),
      createdAt: JsonReader.date(json['created_at']),
      startedAt: JsonReader.date(json['started_at']),
      completedAt: JsonReader.date(json['completed_at']),
      result: json['result'] == null
          ? null
          : PredictionResponseDto.fromJson(
              JsonReader.object(json['result']),
            ).toEntity(),
      error: JsonReader.optionalString(json['error']),
    ),
  );
  ScanJob toEntity() => _value;
}
