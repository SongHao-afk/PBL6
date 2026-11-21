import '../domain/entity/server_status.dart';

class ServerStatusState {
  const ServerStatusState({
    this.connection = ServerConnection.checking,
    this.health,
    this.model,
    this.error,
    this.metadataError,
  });
  final ServerConnection connection;
  final ServerStatus? health;
  final ModelInfo? model;
  final String? error;
  final String? metadataError;
}
