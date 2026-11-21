import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'settings_store.dart';

class SettingsState {
  const SettingsState({
    required this.baseUrl,
    this.theme = ThemeMode.dark,
    this.error,
    this.saving = false,
    this.notice,
  });
  final String baseUrl;
  final ThemeMode theme;
  final String? error;
  final bool saving;
  final String? notice;
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this.store)
    : super(
        SettingsState(
          baseUrl: store.baseUrl,
          theme: ThemeMode.values.firstWhere(
            (e) => e.name == store.theme,
            orElse: () => ThemeMode.dark,
          ),
        ),
      );
  final SettingsStore store;
  Future<void> setTheme(ThemeMode mode) async {
    if (state.saving) return;
    emit(
      SettingsState(baseUrl: state.baseUrl, theme: state.theme, saving: true),
    );
    try {
      await store.saveTheme(mode.name);
      if (!isClosed) emit(SettingsState(baseUrl: store.baseUrl, theme: mode));
    } catch (_) {
      if (!isClosed) {
        emit(
          SettingsState(
            baseUrl: state.baseUrl,
            theme: state.theme,
            error: 'Could not save your theme preference.',
          ),
        );
      }
    }
  }

  Future<void> setServerUrl(String url) =>
      _updateServer(() => store.saveServer(url), 'Server address saved.');

  Future<void> resetServer() =>
      _updateServer(store.resetServer, 'Default server restored.');

  Future<void> _updateServer(
    Future<void> Function() update,
    String notice,
  ) async {
    if (state.saving) return;
    emit(
      SettingsState(baseUrl: state.baseUrl, theme: state.theme, saving: true),
    );
    try {
      await update();
      if (!isClosed) {
        emit(
          SettingsState(
            baseUrl: store.baseUrl,
            theme: state.theme,
            notice: notice,
          ),
        );
      }
    } on FormatException catch (e) {
      if (!isClosed) {
        emit(
          SettingsState(
            baseUrl: state.baseUrl,
            theme: state.theme,
            error: e.message,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          SettingsState(
            baseUrl: state.baseUrl,
            theme: state.theme,
            error: 'Could not update the server connection.',
          ),
        );
      }
    }
  }
}
