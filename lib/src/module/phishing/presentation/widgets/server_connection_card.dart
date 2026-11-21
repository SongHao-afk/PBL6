import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/config/settings_cubit.dart';
import '../../cubit/server_status_cubit.dart';
import '../../cubit/server_status_state.dart';
import 'server_status_indicator.dart';

class ServerConnectionCard extends StatefulWidget {
  const ServerConnectionCard({super.key});
  @override
  State<ServerConnectionCard> createState() => _ServerConnectionCardState();
}

class _ServerConnectionCardState extends State<ServerConnectionCard> {
  late final TextEditingController _server;
  @override
  void initState() {
    super.initState();
    _server = TextEditingController(
      text: context.read<SettingsCubit>().state.baseUrl,
    );
  }

  @override
  void dispose() {
    _server.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<SettingsCubit>().setServerUrl(_server.text);
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<SettingsCubit, SettingsState>(
    listenWhen: (a, b) => a.saving && !b.saving && b.notice != null,
    listener: (context, state) {
      _server.value = TextEditingValue(
        text: state.baseUrl,
        selection: TextSelection.collapsed(offset: state.baseUrl.length),
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.notice!)));
    },
    builder: (context, settings) {
      final scheme = Theme.of(context).colorScheme;
      return SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(Icons.dns_outlined, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Server Connection',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Connect to the computer running U-PIG. You can switch to a hosted server here later.',
              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('server-address-input'),
              controller: _server,
              enabled: !settings.saving,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) {
                if (!settings.saving) _save();
              },
              decoration: InputDecoration(
                labelText: 'PC IP or server URL',
                hintText: '192.168.1.6 or https://api.example.com',
                prefixIcon: const Icon(Icons.lan_outlined),
                helperText:
                    'Enter IP or IP:port. Default LAN port: ${AppConfig.defaultPort}.',
                helperMaxLines: 2,
                errorText: settings.error,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: settings.saving ? null : _save,
                icon: const Icon(Icons.save_outlined, size: 19),
                label: Text(settings.saving ? 'Saving...' : 'Save & connect'),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  onPressed: settings.saving
                      ? null
                      : () => context.read<SettingsCubit>().resetServer(),
                  icon: const Icon(Icons.restore_rounded, size: 17),
                  label: const Text('Use default server'),
                ),
                TextButton.icon(
                  onPressed: settings.saving
                      ? null
                      : () => context.read<ServerStatusCubit>().refresh(),
                  icon: const Icon(Icons.sync_rounded, size: 17),
                  label: const Text('Test connection'),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            Text(
              'CURRENT SERVER',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              settings.baseUrl,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            const ServerStatusIndicator(),
            const SizedBox(height: 10),
            Text(
              'For a LAN connection, keep your phone and PC on the same network. Your address is remembered on this device.',
              style: TextStyle(
                fontSize: 11,
                height: 1.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            const _ServerDetails(),
          ],
        ),
      );
    },
  );
}

class _ServerDetails extends StatelessWidget {
  const _ServerDetails();
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<ServerStatusCubit, ServerStatusState>(
    builder: (context, status) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Model loaded: ${status.health == null
                ? 'Unknown'
                : status.health!.modelLoaded
                ? 'Yes'
                : 'No'}',
            style: const TextStyle(fontSize: 12, height: 1.8),
          ),
          if (status.health != null)
            Text(
              'Browser: ${status.health!.browserEnabled ? 'Enabled' : 'Disabled'}  /  Queue: ${status.health!.active}/${status.health!.capacity}',
              style: const TextStyle(fontSize: 12, height: 1.8),
            ),
          if (status.model?.device != null)
            Text(
              'Device: ${status.model!.device}',
              style: const TextStyle(fontSize: 12, height: 1.8),
            ),
          if (status.model?.epoch != null)
            Text(
              'Epoch: ${status.model!.epoch}',
              style: const TextStyle(fontSize: 12, height: 1.8),
            ),
          if (status.error != null || status.metadataError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                status.error ?? status.metadataError!,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          if (kDebugMode && status.health?.modelError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Model: ${status.health!.modelError}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
        ],
      );
    },
  );
}
