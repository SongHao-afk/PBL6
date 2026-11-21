import 'package:flutter/material.dart';
import '../../../../common/widgets/surface_card.dart';

class ScanErrorView extends StatelessWidget {
  const ScanErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 10),
            const Text(
              'Scan could not complete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(message),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retry scan'),
        ),
        const SizedBox(height: 8),
        const Text(
          'Retrying starts a new request. An earlier server job may still finish.',
          style: TextStyle(fontSize: 12),
        ),
      ],
    ),
  );
}
