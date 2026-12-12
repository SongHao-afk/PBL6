import 'package:flutter/material.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../cubit/scan_state.dart';

class ScanningProgressCard extends StatelessWidget {
  const ScanningProgressCard({
    super.key,
    required this.state,
    required this.onStop,
  });
  final ScanState state;
  final VoidCallback onStop;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.radar, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(switch (state.phase) {
                ScanPhase.queued => 'Queued for analysis',
                ScanPhase.running => 'Running website analysis',
                ScanPhase.validating => 'Validating URL',
                _ => 'Submitting to U-PIG',
              }, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const LinearProgressIndicator(),
        const SizedBox(height: 16),
        Text(state.url, maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 8),
        Text(
          state.phase == ScanPhase.queued
              ? 'Waiting for a worker. Progress will update when the server begins.'
              : 'Đang phân tích website và tra cứu thương hiệu để bổ sung thông tin cho kết quả U-PIG; quá trình này có thể mất vài phút.',
          style: const TextStyle(fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: onStop,
          icon: const Icon(Icons.stop_circle_outlined),
          label: const Text('Stop following'),
        ),
        const Text(
          'Stops monitoring on this device. The server job is not cancelled.',
          style: TextStyle(fontSize: 11),
        ),
      ],
    ),
  );
}
