import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entity/scan_history_item.dart';
import '../../domain/entity/prediction_result.dart';
import '../../domain/entity/scan_failure.dart';
import '../model/prediction_response_dto.dart';
import '../model/json_reader.dart';

class PhishingLocalDataSource {
  PhishingLocalDataSource(this.preferences);
  final SharedPreferences preferences;
  static const key = 'upig.history.v1';
  static const limit = 200;
  Future<void> _tail = Future.value();
  // Serialize read-modify-write operations on the singleton datasource.
  Future<T> _serial<T>(Future<T> Function() action) {
    final future = _tail.then((_) => action());
    _tail = future.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return future;
  }

  List<ScanHistoryItem> _read() {
    final items = <ScanHistoryItem>[];
    for (final raw in preferences.getStringList(key) ?? <String>[]) {
      try {
        final json = JsonReader.object(jsonDecode(raw));
        items.add(
          ScanHistoryItem(
            id: JsonReader.string(json['id']),
            result: PredictionResponseDto.fromJson(
              JsonReader.object(json['result']),
            ).toEntity(),
            type: json['type'] == 'full' ? ScanType.full : ScanType.quick,
            date: DateTime.parse(JsonReader.string(json['date'])),
            scanId: JsonReader.optionalString(json['scan_id']),
          ),
        );
      } catch (_) {
        /* Skip one damaged/obsolete record, preserving the others. */
      }
    }
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> _write(List<ScanHistoryItem> items) async {
    final success = await preferences.setStringList(
      key,
      items
          .take(limit)
          .map(
            (item) => jsonEncode({
              'id': item.id,
              'result': PredictionResponseDto(item.result).toJson(),
              'type': item.type.name,
              'date': item.date.toUtc().toIso8601String(),
              'scan_id': item.scanId,
            }),
          )
          .toList(),
    );
    if (!success) {
      throw const ScanFailure(
        FailureKind.storage,
        'Could not save scan history on this device.',
      );
    }
  }

  Future<List<ScanHistoryItem>> load() => _serial(() async => _read());
  Future<void> save(ScanHistoryItem item) => _serial(() async {
    final items = _read()..removeWhere((e) => e.id == item.id);
    items.add(item);
    items.sort((a, b) => b.date.compareTo(a.date));
    await _write(items);
  });
  Future<void> delete(String id) =>
      _serial(() async => _write(_read()..removeWhere((e) => e.id == id)));
  Future<void> clear() => _serial(() async => _write([]));
}
