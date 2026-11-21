import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/widgets/surface_card.dart';
import '../../cubit/scan_cubit.dart';
import '../../cubit/scan_state.dart';
import '../widgets/url_input_card.dart';
import '../widgets/server_status_indicator.dart';
import '../widgets/scanning_progress_card.dart';
import '../widgets/scan_error_view.dart';
import '../widgets/analysis_overview.dart';

class PhishingHomePage extends StatelessWidget {
  const PhishingHomePage({super.key, this.onOpenSettings});
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(.8, -.9),
          radius: 1.2,
          colors: [scheme.primary.withValues(alpha: .055), Colors.transparent],
        ),
      ),
      child: PageContent(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            scheme.primary,
                            Color.lerp(scheme.primary, scheme.secondary, .45)!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.security_rounded,
                        color: scheme.onPrimary,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'U-PIG',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                              ),
                        ),
                        Text(
                          'LINK SECURITY',
                          style: TextStyle(
                            fontSize: 8,
                            letterSpacing: 2.1,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Flexible(child: ServerStatusIndicator()),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      tooltip: 'Server settings',
                      onPressed: onOpenSettings,
                      icon: const Icon(Icons.settings_outlined, size: 20),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              'BROWSE WITH CONFIDENCE',
              style: TextStyle(
                color: scheme.primary,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Check a website',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: 34,
                height: 1.15,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.1,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'A closer look at the links you trust.',
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 26),
            LayoutBuilder(
              builder: (context, constraints) {
                final scanner = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const UrlInputCard(),
                    BlocBuilder<ScanCubit, ScanState>(
                      buildWhen: (a, b) =>
                          a.phase != b.phase ||
                          a.error != b.error ||
                          a.scanId != b.scanId,
                      builder: (context, state) => AnimatedSize(
                        duration: const Duration(milliseconds: 180),
                        alignment: Alignment.topCenter,
                        child: state.busy
                            ? Padding(
                                padding: const EdgeInsets.only(top: 18),
                                child: ScanningProgressCard(
                                  state: state,
                                  onStop: context.read<ScanCubit>().stop,
                                ),
                              )
                            : state.phase == ScanPhase.failure
                            ? Padding(
                                padding: const EdgeInsets.only(top: 18),
                                child: ScanErrorView(
                                  message: state.error ?? 'Unable to scan.',
                                  onRetry: () =>
                                      context.read<ScanCubit>().retry(),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                );
                if (constraints.maxWidth >= 760) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: scanner),
                      const SizedBox(width: 24),
                      const Expanded(flex: 4, child: AnalysisOverview()),
                    ],
                  );
                }
                return Column(
                  children: [
                    scanner,
                    const SizedBox(height: 28),
                    const AnalysisOverview(),
                  ],
                );
              },
            ),
            const SizedBox(height: 26),
            Text(
              'An extra layer of awareness.\nAI predictions are not a guarantee of safety.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                height: 1.7,
                color: scheme.onSurfaceVariant.withValues(alpha: .8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
