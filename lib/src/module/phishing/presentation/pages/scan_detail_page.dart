import 'package:flutter/material.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../domain/entity/prediction_result.dart';
import '../widgets/scan_features_card.dart';

class ScanDetailPage extends StatelessWidget {
  const ScanDetailPage({super.key, required this.result, required this.type});
  final PredictionResult result;
  final ScanType type;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Technical details')),
    body: PageContent(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          AnalysisDetailsCard(result: result, type: type),
          const SizedBox(height: 20),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading('Model output'),
                SelectableText(
                  'Prediction: ${result.label.wire}\nPhishing probability: ${result.probability}\nDecision threshold: ${result.threshold}\nWarning: ${result.warning ?? 'None reported'}',
                  style: const TextStyle(height: 1.8),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ScanFeaturesCard(result: result),
        ],
      ),
    ),
  );
}
