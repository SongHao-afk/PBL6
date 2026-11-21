import '../../domain/entity/server_status.dart';
import 'json_reader.dart';

class ModelInfoDto {
  const ModelInfoDto(this._value);
  final ModelInfo _value;
  factory ModelInfoDto.fromJson(Map<String, dynamic> json) {
    final thresholds = JsonReader.object(
      json['thresholds'] ?? <String, dynamic>{},
    );
    return ModelInfoDto(
      ModelInfo(
        ready: JsonReader.boolean(json['ready']),
        architecture: JsonReader.optionalString(json['architecture']),
        device: JsonReader.optionalString(json['device']),
        epoch: json['epoch'] == null ? null : JsonReader.integer(json['epoch']),
        thresholds: thresholds.map(
          (k, v) => MapEntry(k, JsonReader.probability(v)),
        ),
        labels: (json['labels'] as List? ?? []).map(JsonReader.string).toList(),
      ),
    );
  }
  ModelInfo toEntity() => _value;
}
