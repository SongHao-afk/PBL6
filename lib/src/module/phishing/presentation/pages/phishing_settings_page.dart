import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../../../core/config/settings_cubit.dart';
import '../../cubit/history_cubit.dart';
import '../widgets/empty_history_view.dart';
import '../widgets/server_connection_card.dart';

class PhishingSettingsPage extends StatelessWidget {
  const PhishingSettingsPage({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SettingsCubit, SettingsState>(
    builder: (context, settings) => PageContent(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SectionHeading(
            'Settings',
            subtitle: 'Your connection. Your preferences. Your data.',
          ),
          const ServerConnectionCard(),
          const SizedBox(height: 20),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading('Application'),
                DropdownButtonFormField<ThemeMode>(
                  initialValue: settings.theme,
                  decoration: const InputDecoration(labelText: 'Appearance'),
                  items: [
                    for (final mode in ThemeMode.values)
                      DropdownMenuItem(
                        value: mode,
                        child: Text(switch (mode) {
                          ThemeMode.system => 'System',
                          ThemeMode.light => 'Light',
                          ThemeMode.dark => 'Dark',
                        }),
                      ),
                  ],
                  onChanged: settings.saving
                      ? null
                      : (mode) {
                          if (mode != null) {
                            context.read<SettingsCubit>().setTheme(mode);
                          }
                        },
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    final history = context.read<HistoryCubit>();
                    if (await confirmClearHistory(context)) {
                      await history.clear();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              history.state.error ?? 'Scan history cleared',
                            ),
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('Clear scan history'),
                ),
                const SizedBox(height: 16),
                const Text(
                  'U-PIG · version 0.1.0',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeading('About U-PIG'),
                Text(
                  'URL Byte Transformer + numeric URL features\nHTML Byte-CNN + security features\nMobileNetV3-Small visual encoder\nTyped relational graph + binary classifier',
                  style: TextStyle(height: 1.9, fontSize: 13),
                ),
                SizedBox(height: 20),
                Text('Privacy', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 8),
                Text(
                  'Submitted URLs are sent to your configured API. Full Scan asks the server to visit the public website. URLs may include private query parameters; remove sensitive information before scanning. Completed results stay in local history until deleted, or until the 200-record limit replaces older scans. No HTML, screenshots or API keys are stored in history.',
                  style: TextStyle(fontSize: 12, height: 1.7),
                ),
                SizedBox(height: 20),
                Text(
                  'AI predictions are an assessment, not a certificate of safety. Never rely on a single signal when sharing credentials or payment details.',
                  style: TextStyle(fontSize: 12, height: 1.7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}
