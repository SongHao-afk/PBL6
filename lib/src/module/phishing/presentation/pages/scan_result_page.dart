import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../../../core/di/injection.dart';
import '../../domain/usecase/scan_usecases.dart';
import '../../domain/entity/prediction_result.dart';
import '../widgets/prediction_result_card.dart';
import '../widgets/brand_analysis_card.dart';
import '../widgets/captured_screenshot_card.dart';
import '../widgets/explanation_card.dart';
import '../widgets/scan_features_card.dart';
import 'scan_detail_page.dart';

class ScanResultPage extends StatelessWidget {
  const ScanResultPage({
    super.key,
    required this.result,
    required this.type,
    this.notice,
    this.onScan,
    this.screenshotLoader,
    this.explanationLoader,
  });
  final PredictionResult result;
  final ScanType type;
  final String? notice;
  final VoidCallback? onScan;

  /// Fetches the captured screenshot; defaults to the app's API client.
  final ScreenshotLoader? screenshotLoader;

  /// Fetches the Vietnamese explanation; defaults to the app's API client.
  final ExplanationLoader? explanationLoader;

  ScreenshotLoader? get _loader =>
      screenshotLoader ??
      (locator.isRegistered<GetScanScreenshotUseCase>()
          ? locator<GetScanScreenshotUseCase>().call
          : null);
  ExplanationLoader? get _explanationLoader =>
      explanationLoader ??
      (locator.isRegistered<GetScanExplanationUseCase>()
          ? locator<GetScanExplanationUseCase>().call
          : null);
  void _goToScanner(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    onScan?.call();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scan result')),
    body: PageContent(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SectionHeading(
            'Evidence, made clear.',
            subtitle: 'Your website risk assessment from U-PIG.',
          ),
          PredictionResultCard(result: result),
          const SizedBox(height: 20),
          if (type == ScanType.full) ...[
            CapturedScreenshotCard(result: result, loader: _loader),
            const SizedBox(height: 20),
          ],
          BrandAnalysisCard(result: result),
          const SizedBox(height: 20),
          if (type == ScanType.full) ...[
            ExplanationCard(result: result, loader: _explanationLoader),
            const SizedBox(height: 20),
          ],
          if (type == ScanType.full && result.mode != AnalysisMode.full) ...[
            SurfaceCard(
              child: Text(
                result.mode == AnalysisMode.url
                    ? 'URL-only fallback: the server could not collect enough HTML or screenshot data for this Full Scan.'
                    : 'Partial analysis: the server used ${result.mode.wire}. Some requested modalities were unavailable.',
                style: const TextStyle(height: 1.5),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (result.warning != null) ...[
            SurfaceCard(
              child: Text(
                'Server warning: ${result.warning}',
                style: const TextStyle(height: 1.5),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (notice != null) ...[
            SurfaceCard(child: Text(notice!)),
            const SizedBox(height: 16),
          ],
          ScanFeaturesCard(result: result),
          const SizedBox(height: 20),
          AnalysisDetailsCard(result: result, type: type),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: () => _goToScanner(context),
                icon: const Icon(Icons.radar),
                label: const Text('Scan Again'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    await Clipboard.setData(
                      ClipboardData(
                        text:
                            'U-PIG: ${result.label.wire}\nURL: ${result.url}\nPhishing probability: ${(result.probability * 100).toStringAsFixed(4)}%\nThreshold: ${(result.threshold * 100).toStringAsFixed(4)}%\nRequested: ${type.name}; used: ${result.mode.wire}\nURL/HTML/screenshot: ${result.features.url}/${result.features.html}/${result.features.screenshot}\nTime: ${result.elapsedMs} ms\nFinal URL: ${result.finalUrl ?? 'N/A'}\nWarning: ${result.warning ?? 'None'}\nAI predictions are not a safety guarantee.',
                      ),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Result copied to clipboard'),
                        ),
                      );
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Could not copy the result.'),
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Copy Result'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ScanDetailPage(result: result, type: type),
                  ),
                ),
                icon: const Icon(Icons.manage_search),
                label: const Text('View Details'),
              ),
              TextButton(
                onPressed: () => _goToScanner(context),
                child: const Text('Back to Home'),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}
