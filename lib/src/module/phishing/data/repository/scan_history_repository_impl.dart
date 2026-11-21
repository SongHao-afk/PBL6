import '../../domain/entity/scan_history_item.dart';
import '../../domain/repository/scan_history_repository.dart';
import '../datasource/phishing_local_data_source.dart';

class ScanHistoryRepositoryImpl implements ScanHistoryRepository {
  const ScanHistoryRepositoryImpl(this.local);
  final PhishingLocalDataSource local;
  @override
  Future<List<ScanHistoryItem>> load() => local.load();
  @override
  Future<void> save(ScanHistoryItem item) => local.save(item);
  @override
  Future<void> delete(String id) => local.delete(id);
  @override
  Future<void> clear() => local.clear();
}
