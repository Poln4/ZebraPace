import '../models/activity.dart';

/// Standard intensity bands (Ainsworth compendium / WHO): under 3 METs is
/// light, 3 to under 6 moderate, 6 and up vigorous.
enum EffortBand {
  light,
  moderate,
  vigorous;

  static EffortBand of(double mets) => mets < 3
      ? EffortBand.light
      : mets < 6
          ? EffortBand.moderate
          : EffortBand.vigorous;
}

/// Total effort compared with the period before, same length.
enum EffortChange { less, similar, more }

class MetsSummary {
  const MetsSummary({
    required this.totalMetMinutes,
    required this.totalActiveEnergyKcal,
    this.workouts = 0,
    this.minutesByBand = const {},
  });

  final double totalMetMinutes;
  final double totalActiveEnergyKcal;

  /// Workouts with a METs value — the only ones that can be placed in a band.
  final int workouts;
  final Map<EffortBand, int> minutesByBand;

  bool get hasData => totalMetMinutes > 0 || totalActiveEnergyKcal > 0;

  int minutesIn(EffortBand band) => minutesByBand[band] ?? 0;
  int get totalMinutes => minutesByBand.values.fold(0, (a, b) => a + b);

  /// The band holding the most workout minutes; ties go to the lighter one.
  EffortBand? get mostly {
    if (totalMinutes == 0) return null;
    EffortBand? best;
    for (final band in EffortBand.values) {
      if (best == null || minutesIn(band) > minutesIn(best)) best = band;
    }
    return best;
  }

  /// Within ±15% reads as similar; null when there's nothing to compare.
  EffortChange? comparedWith(MetsSummary? previous) {
    if (previous == null || previous.totalMetMinutes <= 0 || totalMetMinutes <= 0) return null;
    final ratio = totalMetMinutes / previous.totalMetMinutes;
    if (ratio > 1.15) return EffortChange.more;
    if (ratio < 0.85) return EffortChange.less;
    return EffortChange.similar;
  }
}

/// Additive-only, per the plan (§4): never wired into the pacing/caution-line
/// algorithm, which stays steps-based only.
class MetsSummaryService {
  MetsSummary summarize(List<Activity> activities) {
    double metMinutes = 0;
    double energyKcal = 0;
    var workouts = 0;
    final byBand = <EffortBand, int>{};
    for (final a in activities) {
      final mm = a.metMinutes;
      if (mm != null) metMinutes += mm;
      if (a.activeEnergyKcal != null) energyKcal += a.activeEnergyKcal!;
      final mets = a.metsAvg;
      if (mets != null && mets > 0) {
        workouts++;
        final band = EffortBand.of(mets);
        byBand[band] = (byBand[band] ?? 0) + a.durationMin;
      }
    }
    return MetsSummary(
      totalMetMinutes: metMinutes,
      totalActiveEnergyKcal: energyKcal,
      workouts: workouts,
      minutesByBand: byBand,
    );
  }
}
