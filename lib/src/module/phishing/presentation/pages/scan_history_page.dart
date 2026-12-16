import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../cubit/history_cubit.dart';
import '../../cubit/history_state.dart';
import '../../domain/entity/prediction_result.dart';
import '../widgets/scan_history_tile.dart';
import '../widgets/empty_history_view.dart';
import 'scan_result_page.dart';

class ScanHistoryPage extends StatelessWidget {
  const ScanHistoryPage({super.key, required this.onScan});
  final VoidCallback onScan;
  @override
  Widget build(BuildContext context) => BlocBuilder<HistoryCubit, HistoryState>(
    builder: (context, state) {
      final cubit = context.read<HistoryCubit>();
      final visible = state.visible;
      return PageContent(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Scan history',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Refresh history',
                          onPressed: state.loading ? null : cubit.load,
                          icon: const Icon(Icons.refresh),
                        ),
                        IconButton(
                          tooltip: 'Clear all history',
                          onPressed: state.items.isEmpty
                              ? null
                              : () async {
                                  if (await confirmClearHistory(context)) {
                                    await cubit.clear();
                                  }
                                },
                          icon: const Icon(Icons.delete_sweep_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('Your past checks, all in one place.'),
                    const SizedBox(height: 20),
                    TextField(
                      onChanged: cubit.search,
                      decoration: const InputDecoration(
                        hintText: 'Search URL',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final (label, value)
                            in <(String, PredictionLabel?)>[
                              ('All', null),
                              ('Phishing', PredictionLabel.phishing),
                              ('Benign', PredictionLabel.benign),
                            ])
                          ChoiceChip(
                            showCheckmark: false,
                            label: Text(label),
                            selected: state.filter == value,
                            onSelected: (_) => cubit.filter(value),
                          ),
                      ],
                    ),
                    if (state.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          state.error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (state.loading)
              const SliverToBoxAdapter(child: LinearProgressIndicator()),
            if (visible.isEmpty)
              SliverToBoxAdapter(
                child: EmptyHistoryView(
                  onScan: onScan,
                  filtered: state.items.isNotEmpty,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverList.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    return ScanHistoryTile(
                      item: item,
                      onDelete: () => cubit.delete(item.id),
                      onOpen: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ScanResultPage(
                            result: item.result,
                            type: item.type,
                            onScan: onScan,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      );
    },
  );
}
