import 'package:flutter/material.dart';

class PhishingProbabilityIndicator extends StatelessWidget {
  const PhishingProbabilityIndicator({
    super.key,
    required this.probability,
    required this.threshold,
    required this.color,
  });
  final double probability, threshold;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Expanded(
            child: Text(
              'Phishing probability',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            '${(probability * 100).toStringAsFixed(2)}%',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 500),
        tween: Tween(begin: 0, end: probability),
        builder: (_, value, __) => LinearProgressIndicator(
          value: value.clamp(0, 1),
          color: color,
          backgroundColor: color.withValues(alpha: .12),
          minHeight: 9,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        'Decision threshold: ${(threshold * 100).toStringAsFixed(2)}% · model probability, not a safety guarantee',
        style: TextStyle(
          fontSize: 12,
          height: 1.5,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}
