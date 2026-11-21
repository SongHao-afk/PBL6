import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/entity/prediction_result.dart';
import '../domain/usecase/history_usecases.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._get, this._delete) : super(HistoryState());
  final GetScanHistoryUseCase _get;
  final DeleteScanHistoryUseCase _delete;
  int _revision = 0;
  Future<void> load() async {
    final revision = ++_revision;
    emit(
      HistoryState(
        items: state.items,
        query: state.query,
        filter: state.filter,
        loading: true,
      ),
    );
    try {
      final items = await _get();
      items.sort((a, b) => b.date.compareTo(a.date));
      if (!isClosed && revision == _revision) {
        emit(
          HistoryState(items: items, query: state.query, filter: state.filter),
        );
      }
    } catch (_) {
      if (!isClosed && revision == _revision) {
        _error('Could not load local scan history.');
      }
    }
  }

  void search(String query) => emit(
    HistoryState(
      items: state.items,
      query: query,
      filter: state.filter,
      loading: state.loading,
    ),
  );
  void filter(PredictionLabel? label) => emit(
    HistoryState(
      items: state.items,
      query: state.query,
      filter: label,
      loading: state.loading,
    ),
  );
  Future<void> delete(String id) async {
    try {
      await _delete(id);
      if (!isClosed) await load();
    } catch (_) {
      if (!isClosed) _error('Could not delete this scan.');
    }
  }

  Future<void> clear() async {
    try {
      await _delete.clear();
      if (!isClosed) await load();
    } catch (_) {
      if (!isClosed) _error('Could not clear scan history.');
    }
  }

  void _error(String message) => emit(
    HistoryState(
      items: state.items,
      query: state.query,
      filter: state.filter,
      error: message,
    ),
  );
}
