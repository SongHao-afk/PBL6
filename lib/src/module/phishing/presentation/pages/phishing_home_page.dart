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
    return PageContent(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.shield_outlined,
                  color: scheme.onPrimary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'U-PIG',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      'LINK PROTECTION',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 9,
                        letterSpacing: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'App settings',
                onPressed: onOpenSettings,
                icon: const Icon(Icons.tune_rounded, size: 21),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF163248), Color(0xFF0B202D)],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFF2A535D)),
            ),
            child: Stack(
              children: [
                const Positioned(
                  right: -16,
                  top: -4,
                  child: Icon(
                    Icons.security_rounded,
                    size: 130,
                    color: Color(0x142DD4BF),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'THINK BEFORE YOU CLICK',
                      style: TextStyle(
                        color: Color(0xFF67E8D1),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Check a website',
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.9,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Spot suspicious links with a closer look at the website behind them.',
                      style: TextStyle(
                        color: Color(0xFFBDD0DD),
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Align(
            alignment: Alignment.centerLeft,
            child: ServerStatusIndicator(),
          ),
          const SizedBox(height: 14),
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
              const overview = SurfaceCard(child: AnalysisOverview());
              if (constraints.maxWidth >= 760)
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: scanner),
                    const SizedBox(width: 20),
                    const Expanded(flex: 4, child: overview),
                  ],
                );
              return Column(
                children: [scanner, const SizedBox(height: 22), overview],
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            'AI analysis adds context. Always use your own judgment.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 11,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
