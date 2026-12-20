import 'package:flutter_test/flutter_test.dart';
import 'package:zebrapace_app/domain/models/activity.dart';
import 'package:zebrapace_app/domain/services/mets_summary_service.dart';

void main() {
  final service = MetsSummaryService();

  test('sums MET-minutes and active energy across activities, skipping missing values', () {
    final activities = [
      const Activity(
          id: '1', date: '2026-01-01', activityName: 'Walk', durationMin: 30,
          metsAvg: 3.5, activeEnergyKcal: 120),
      const Activity(
          id: '2', date: '2026-01-01', activityName: 'Yoga', durationMin: 20,
          metsAvg: 2.5, activeEnergyKcal: 60),
      // No METs/energy data (manual entry, never estimated) — must not crash.
      const Activity(id: '3', date: '2026-01-02', activityName: 'Gardening', durationMin: 15),
    ];

    final summary = service.summarize(activities);
    expect(summary.totalMetMinutes, closeTo(3.5 * 30 + 2.5 * 20, 0.001));
    expect(summary.totalActiveEnergyKcal, closeTo(180, 0.001));
    expect(summary.hasData, isTrue);
  });

  test('empty list has no data', () {
    final summary = service.summarize(const []);
    expect(summary.hasData, isFalse);
  });

  test('effort bands: under 3 METs light, 3 to under 6 moderate, 6+ vigorous', () {
    expect(EffortBand.of(2.9), EffortBand.light);
    expect(EffortBand.of(3.0), EffortBand.moderate);
    expect(EffortBand.of(5.9), EffortBand.moderate);
    expect(EffortBand.of(6.0), EffortBand.vigorous);
  });

  Activity act(String id, int min, double? mets) => Activity(
      id: id, date: '2026-01-01', activityName: 'x', durationMin: min, metsAvg: mets);

  test('minutes per band, workout count and the usual level', () {
    final summary = service.summarize([
      act('1', 30, 3.5), // moderate
      act('2', 40, 3.5), // moderate
      act('3', 20, 2.5), // light
      act('4', 10, 9.8), // vigorous
      act('5', 15, null), // no METs: not counted in bands
    ]);
    expect(summary.workouts, 4);
    expect(summary.minutesIn(EffortBand.light), 20);
    expect(summary.minutesIn(EffortBand.moderate), 70);
    expect(summary.minutesIn(EffortBand.vigorous), 10);
    expect(summary.totalMinutes, 100);
    expect(summary.mostly, EffortBand.moderate);
  });

  test('a tie goes to the lighter level', () {
    final summary = service.summarize([act('1', 30, 2.0), act('2', 30, 4.0)]);
    expect(summary.mostly, EffortBand.light);
  });

  test('compared with the period before: ±15% reads as about the same', () {
    final now = service.summarize([act('1', 100, 3.0)]); // 300 MET-min
    expect(now.comparedWith(service.summarize([act('p', 100, 3.0)])), EffortChange.similar);
    expect(now.comparedWith(service.summarize([act('p', 60, 3.0)])), EffortChange.more);
    expect(now.comparedWith(service.summarize([act('p', 150, 3.0)])), EffortChange.less);
    expect(now.comparedWith(service.summarize(const [])), isNull);
    expect(now.comparedWith(null), isNull);
  });
}
