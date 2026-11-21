import 'package:flutter/material.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../domain/entity/prediction_result.dart';

class ScanFeaturesCard extends StatelessWidget {
  const ScanFeaturesCard({super.key, required this.result});
  final PredictionResult result;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Modalities used',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 18),
        for (final item in [
          (Icons.link, 'URL Analysis', result.features.url),
          (Icons.code, 'HTML Analysis', result.features.html),
          (
            Icons.image_outlined,
            'Screenshot Analysis',
            result.features.screenshot,
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Icon(
                  item.$1,
                  size: 21,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(item.$2)),
                Icon(
                  item.$3
                      ? Icons.check_circle_outline
                      : Icons.remove_circle_outline,
                  size: 16,
                  color: item.$3
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(width: 6),
                Text(
                  item.$3 ? 'Available' : 'Unavailable',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        const Text(
          'Capture status describes what the server collected. No website preview is loaded on this device.',
          style: TextStyle(fontSize: 12, height: 1.5),
        ),
      ],
    ),
  );
}

class AnalysisDetailsCard extends StatelessWidget {
  const AnalysisDetailsCard({
    super.key,
    required this.result,
    required this.type,
  });
  final PredictionResult result;
  final ScanType type;
  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Original URL', result.url),
      if (result.finalUrl != null) ('Final URL', result.finalUrl!),
      ('Requested scan', type == ScanType.quick ? 'Quick Scan' : 'Full Scan'),
      ('Analysis mode', result.mode.wire),
      ('Processing time', '${result.elapsedMs} ms'),
      ('HTTP status', result.httpStatus?.toString() ?? 'Not available'),
      ('HTML capture', result.htmlStatus),
      ('Screenshot capture', result.screenshotStatus),
      ('Crawl attempts', '${result.crawlAttempts}'),
    ];
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Analysis details',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final label = Text(
                    row.$1,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  );
                  final value = SelectableText(
                    row.$2,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  );
                  return constraints.maxWidth < 420
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [label, const SizedBox(height: 5), value],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(width: 160, child: label),
                            Expanded(child: value),
                          ],
                        );
                },
              ),
            ),
        ],
      ),
    );
  }
}
