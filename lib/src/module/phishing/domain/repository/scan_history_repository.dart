import '../entity/scan_history_item.dart';

abstract interface class ScanHistoryRepository {
  Future<List<ScanHistoryItem>> load();
  Future<void> save(ScanHistoryItem item);
  Future<void> delete(String id);
  Future<void> clear();
}
