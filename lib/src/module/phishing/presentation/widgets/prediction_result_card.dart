import 'package:flutter/material.dart';
import '../../../../common/theme/app_theme.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../domain/entity/prediction_result.dart';
import 'phishing_probability_indicator.dart';

class PredictionResultCard extends StatelessWidget {
  const PredictionResultCard({super.key, required this.result});
  final PredictionResult result;
  @override
  Widget build(BuildContext context) {
    final phishing = result.label == PredictionLabel.phishing;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = phishing
        ? (dark ? AppTheme.danger : const Color(0xFFB32742))
        : (dark ? AppTheme.safe : const Color(0xFF006A51));
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              phishing
                  ? Icons.gpp_maybe_outlined
                  : Icons.verified_user_outlined,
              size: 42,
              color: color,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'U-PIG ASSESSMENT',
            style: TextStyle(fontSize: 11, letterSpacing: 2, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            result.label.wire,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            phishing
                ? 'This website shows signs of phishing. Avoid sharing passwords, payment information or personal data.'
                : 'The model classified this URL as benign. Remain cautious with sensitive information and unexpected requests.',
            style: TextStyle(
              height: 1.6,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(),
          ),
          PhishingProbabilityIndicator(
            probability: result.probability,
            threshold: result.threshold,
            color: color,
          ),
        ],
      ),
    );
  }
}
