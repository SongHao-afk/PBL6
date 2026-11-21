import '../domain/entity/prediction_result.dart';
import '../domain/entity/scan_history_item.dart';

class HistoryState {
  HistoryState({
    List<ScanHistoryItem> items = const [],
    this.query = '',
    this.filter,
    this.loading = false,
    this.error,
  }) : items = List.unmodifiable(items);
  final List<ScanHistoryItem> items;
  final String query;
  final PredictionLabel? filter;
  final bool loading;
  final String? error;
  List<ScanHistoryItem> get visible => items
      .where(
        (e) =>
            (filter == null || e.result.label == filter) &&
            e.url.toLowerCase().contains(query.toLowerCase().trim()),
      )
      .toList();
}
