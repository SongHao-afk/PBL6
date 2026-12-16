import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../domain/entity/prediction_result.dart';

typedef ScreenshotLoader = Future<Uint8List> Function(String path);

/// The viewport screenshot the server captured during a Full Scan, or why there is none.
class CapturedScreenshotCard extends StatefulWidget {
  const CapturedScreenshotCard({super.key, required this.result, this.loader});
  final PredictionResult result;
  final ScreenshotLoader? loader;

  @override
  State<CapturedScreenshotCard> createState() => _CapturedScreenshotCardState();

  /// Plain-language reason when no screenshot is shown.
  static String missingReason(PredictionResult result) {
    final status = result.screenshotStatus;
    if (result.features.screenshot) {
      return 'The model used a screenshot, but this result does not include a copy to show '
          '(older server or saved scan).';
    }
    if (status == 'HTTP_403_BLOCKED' || status == 'HTTP_429_BLOCKED') {
      return 'No screenshot: the website blocked the server\'s automated browser '
          '(anti-bot protection, HTTP ${status.substring(5, 8)}). '
          'The result uses the signals that were available.';
    }
    if (status == 'BOT_CHALLENGE') {
      return 'No screenshot: the website showed a bot check (for example Cloudflare) instead of the page.';
    }
    if (status.startsWith('HTTP_')) {
      return 'No screenshot: the website returned an error (HTTP ${status.substring(5)}).';
    }
    if (status.startsWith('BLANK_')) {
      return 'No screenshot: the page was blank when the server captured it.';
    }
    if (status == 'DIFFERENT_FINAL_URL_SKIPPED') {
      return 'Screenshot skipped: the browser ended on a different page than the HTML.';
    }
    return 'No screenshot could be captured ($status).';
  }
}

class _CapturedScreenshotCardState extends State<CapturedScreenshotCard> {
  Future<Uint8List>? _image;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CapturedScreenshotCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result.screenshotUrl != widget.result.screenshotUrl) _load();
  }

  void _load() {
    final path = widget.result.screenshotUrl;
    final loader = widget.loader;
    _image = path == null || loader == null ? null : loader(path);
  }

  void _openFull(Uint8List bytes) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Captured screenshot')),
        body: InteractiveViewer(
          maxScale: 6,
          child: Center(child: Image.memory(bytes)),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final note = TextStyle(
      fontSize: 12,
      height: 1.5,
      color: scheme.onSurfaceVariant,
    );
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: 21,
                color: scheme.primary,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Captured screenshot',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_image == null)
            Text(
              CapturedScreenshotCard.missingReason(widget.result),
              style: note,
            )
          else ...[
            Text(
              'What the server saw when it opened the link (1440×900 viewport). Tap to enlarge.',
              style: note,
            ),
            const SizedBox(height: 14),
            FutureBuilder<Uint8List>(
              future: _image,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Could not load the screenshot. The server keeps it for about an hour after the scan, '
                    'and loses it when it restarts.',
                    style: note,
                  );
                }
                final bytes = snapshot.data;
                return ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: bytes == null
                        ? ColoredBox(
                            color: scheme.surfaceContainerHighest,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : Semantics(
                            button: true,
                            label: 'Enlarge screenshot',
                            child: InkWell(
                              onTap: () => _openFull(bytes),
                              child: Image.memory(
                                bytes,
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                gaplessPlayback: true,
                                semanticLabel:
                                    'Screenshot of ${widget.result.finalUrl ?? widget.result.url}',
                              ),
                            ),
                          ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
