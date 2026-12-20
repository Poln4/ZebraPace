import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/sources.dart';
import '../../../../core/theme/zebra_theme.dart';
import '../../../../data/healthkit/health_kit_service.dart';
import '../../../../domain/services/mets_summary_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../widgets/section_card.dart';
import 'insights_providers.dart';
import 'insights_range.dart';

/// How hard the added watch workouts were, in plain words: the usual
/// effort level, minutes per level with everyday examples, and a
/// comparison with the period before. METs and kcal stay as a footnote.
///
/// Additive-only summary (plan §4) — never wired into the pacing algorithm.
/// Only shows once there's at least one activity with METs/energy data,
/// which today only comes from confirmed HealthKit workout imports.
class MetsSummaryWidget extends ConsumerWidget {
  const MetsSummaryWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(metsSummaryInRangeProvider);
    if (!summary.hasData) return const SizedBox.shrink();
    final previous = ref.watch(metsSummaryPreviousProvider).valueOrNull;
    final days = ref.watch(insightsDateRangeProvider).days;
    final mostly = summary.mostly;
    final change = summary.comparedWith(previous);

    return SectionCard(
      title: l10n.metsSummaryWidgetTitle,
      caption: usesHealthConnect
          ? l10n.metsSummaryWidgetCaptionHealthConnect
          : l10n.metsSummaryWidgetCaption,
      sources: const [SourceTopic.mets],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mostly != null) ...[
            Text(effortMostlyLabel(l10n, mostly),
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16, color: ZebraColors.brandTealText)),
            const SizedBox(height: 2),
            Text(
              l10n.effortWorkoutsLine(summary.workouts, effortDuration(l10n, summary.totalMinutes)),
              style: TextStyle(fontSize: 13, color: ZebraColors.secondaryText),
            ),
            const SizedBox(height: 10),
            for (final band in EffortBand.values)
              _BandRow(
                band: band,
                minutes: summary.minutesIn(band),
                share: summary.minutesIn(band) / summary.totalMinutes,
              ),
          ],
          if (change != null) ...[
            const SizedBox(height: 4),
            Text(_changeLabel(l10n, change, days),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 8),
          Text(
            l10n.effortFootnote(
              summary.totalMetMinutes.toStringAsFixed(0),
              summary.totalActiveEnergyKcal.toStringAsFixed(0),
            ),
            style: TextStyle(fontSize: 11.5, color: ZebraColors.secondaryText),
          ),
        ],
      ),
    );
  }

  static String _changeLabel(AppLocalizations l10n, EffortChange change, int days) =>
      switch (change) {
        EffortChange.more => l10n.effortComparedMore(days),
        EffortChange.similar => l10n.effortComparedSimilar(days),
        EffortChange.less => l10n.effortComparedLess(days),
      };
}

String effortMostlyLabel(AppLocalizations l10n, EffortBand band) => switch (band) {
      EffortBand.light => l10n.effortMostlyLight,
      EffortBand.moderate => l10n.effortMostlyModerate,
      EffortBand.vigorous => l10n.effortMostlyVigorous,
    };

/// "light effort" — for one workout, e.g. the detected-workout card.
String effortInlineLabel(AppLocalizations l10n, EffortBand band) => switch (band) {
      EffortBand.light => l10n.effortInlineLight,
      EffortBand.moderate => l10n.effortInlineModerate,
      EffortBand.vigorous => l10n.effortInlineVigorous,
    };

/// "45 min" under an hour, "2 h 10 min" from there.
String effortDuration(AppLocalizations l10n, int minutes) => minutes < 60
    ? l10n.effortMinutes(minutes)
    : l10n.effortHoursMinutes(minutes ~/ 60, minutes % 60);

class _BandRow extends StatelessWidget {
  const _BandRow({required this.band, required this.minutes, required this.share});

  final EffortBand band;
  final int minutes;
  final double share;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, example) = switch (band) {
      EffortBand.light => (l10n.effortBandLight, l10n.effortBandLightExample),
      EffortBand.moderate => (l10n.effortBandModerate, l10n.effortBandModerateExample),
      EffortBand.vigorous => (l10n.effortBandVigorous, l10n.effortBandVigorousExample),
    };
    final empty = minutes == 0;
    final color = empty ? ZebraColors.secondaryText : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: label,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: color)),
                    TextSpan(
                        text: ' · $example',
                        style: TextStyle(fontSize: 12, color: ZebraColors.secondaryText)),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              Text(effortDuration(l10n, minutes),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  Container(color: ZebraColors.bg),
                  FractionallySizedBox(
                    widthFactor: share.clamp(0.0, 1.0),
                    child: Container(color: ZebraColors.brandTeal),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
