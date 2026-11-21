import '../entity/scan_history_item.dart';
import '../repository/scan_history_repository.dart';

class GetScanHistoryUseCase {
  const GetScanHistoryUseCase(this.repository);
  final ScanHistoryRepository repository;
  Future<List<ScanHistoryItem>> call() => repository.load();
}

class SaveScanHistoryUseCase {
  const SaveScanHistoryUseCase(this.repository);
  final ScanHistoryRepository repository;
  Future<void> call(ScanHistoryItem item) => repository.save(item);
}

class DeleteScanHistoryUseCase {
  const DeleteScanHistoryUseCase(this.repository);
  final ScanHistoryRepository repository;
  Future<void> call(String id) => repository.delete(id);
  Future<void> clear() => repository.clear();
}
