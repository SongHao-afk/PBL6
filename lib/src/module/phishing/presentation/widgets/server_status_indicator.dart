import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/server_status_cubit.dart';
import '../../cubit/server_status_state.dart';
import '../../domain/entity/server_status.dart';

class ServerStatusIndicator extends StatelessWidget {
  const ServerStatusIndicator({super.key});
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<ServerStatusCubit, ServerStatusState>(
    builder: (context, state) {
      final (text, color) = switch (state.connection) {
        ServerConnection.checking => (
          'Checking server',
          Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        ServerConnection.offline => (
          'Server offline',
          Theme.of(context).colorScheme.error,
        ),
        ServerConnection.unavailable => (
          'Model unavailable',
          const Color(0xFFE7AD5D),
        ),
        ServerConnection.ready when state.metadataError != null => (
          'Service needs attention',
          const Color(0xFFE7AD5D),
        ),
        ServerConnection.ready => ('Model ready', const Color(0xFF60C5A5)),
      };
      return Tooltip(
        message:
            '$text. ${state.error ?? state.metadataError ?? 'Tap to refresh service status'}',
        child: ActionChip(
          avatar: Icon(Icons.circle, size: 9, color: color),
          label: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 12),
          ),
          onPressed: state.connection == ServerConnection.checking
              ? null
              : () => context.read<ServerStatusCubit>().refresh(),
          side: BorderSide(color: color.withValues(alpha: .25)),
          backgroundColor: color.withValues(alpha: .07),
        ),
      );
    },
  );
}
