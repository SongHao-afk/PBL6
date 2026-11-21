import 'package:flutter/material.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../domain/entity/scan_history_item.dart';
import '../../domain/entity/prediction_result.dart';

class ScanHistoryTile extends StatelessWidget {
  const ScanHistoryTile({
    super.key,
    required this.item,
    required this.onOpen,
    required this.onDelete,
  });
  final ScanHistoryItem item;
  final VoidCallback onOpen, onDelete;
  @override
  Widget build(BuildContext context) {
    final color = item.result.label == PredictionLabel.phishing
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    final date = item.date.toLocal();
    final stamp =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onOpen,
        child: SurfaceCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(
                item.result.label == PredictionLabel.phishing
                    ? Icons.gpp_maybe_outlined
                    : Icons.verified_user_outlined,
                color: color,
                size: 28,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.url,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 5,
                      children: [
                        Text(
                          item.result.label.wire,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        Text(
                          '${(item.result.probability * 100).toStringAsFixed(2)}%',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          item.type == ScanType.quick ? 'Quick' : 'Full',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      stamp,
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete scan',
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
