import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../../domain/services/hr_exertion_service.dart';
import '../../../../domain/services/long_term_pem_service.dart';
import '../../../../domain/services/mets_summary_service.dart';
import '../../../../domain/services/period_comparison_service.dart';
import '../../../../domain/services/pem_service.dart';
import '../../../../domain/services/readiness_service.dart';
import '../../../../domain/services/weather_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/plus_providers.dart';
import 'insights_range.dart';

/// One day of the heart trend: resting HR and HRV (logged value first,
/// then Apple Health / Health Connect) plus the logged lowest sleeping HR.
typedef HeartTrendDay = ({double? resting, double? sleepingMin, double? hrv});

/// The Insights range's heart trend, keyed by date. Works without a watch:
/// anything typed into the Sleep section shows up too.
final heartTrendInRangeProvider =
    FutureProvider.autoDispose<Map<String, HeartTrendDay>>((ref) async {
  final range = ref.watch(insightsDateRangeProvider);
  final logs = await ref.watch(dailyLogsInRangeProvider.future);
  var health = <String, AutonomicReading>{};
  if (!kIsWeb && await ref.watch(healthKitEnabledProvider.future)) {
    health = await ref.watch(healthKitServiceProvider).getAutonomicReadings(
          dateFromKey(range.start),
          dateFromKey(range.end).add(const Duration(days: 1)),
        );
  }
  final logged = {for (final l in logs) l.date: l};
  return {
    for (final d in {...health.keys, ...logged.keys})
      d: (
        resting: logged[d]?.restingHeartRate?.toDouble() ?? health[d]?.restingHeartRate,
        sleepingMin: logged[d]?.sleepHeartRateMin?.toDouble(),
        hrv: logged[d]?.hrvMs ?? health[d]?.hrvMs,
      ),
  };
});

final dailyLogsInRangeProvider = FutureProvider.autoDispose((ref) {
  final range = ref.watch(insightsDateRangeProvider);
  return ref.watch(dailyLogRepositoryProvider).getRange(range.start, range.end);
});

final activitiesInRangeProvider = FutureProvider.autoDispose((ref) {
  final range = ref.watch(insightsDateRangeProvider);
  return ref.watch(activityRepositoryProvider).getRange(range.start, range.end);
});

final metsSummaryInRangeProvider = Provider.autoDispose((ref) {
  final activities = ref.watch(activitiesInRangeProvider).valueOrNull ?? const [];
  return ref.watch(metsSummaryServiceProvider).summarize(activities);
});

/// The same summary for the equal-length period just before the range, so
/// the effort card can say "more / about the same / less". Null for the
/// All range, which has no period before it.
final metsSummaryPreviousProvider = FutureProvider.autoDispose<MetsSummary?>((ref) async {
  if (ref.watch(effectiveInsightsRangeOptionProvider) == InsightsRangeOption.all) return null;
  final range = ref.watch(insightsDateRangeProvider);
  final start = dateFromKey(range.start);
  final previous = await ref.watch(activityRepositoryProvider).getRange(
        dateKey(start.subtract(Duration(days: range.days))),
        dateKey(start.subtract(const Duration(days: 1))),
      );
  return ref.watch(metsSummaryServiceProvider).summarize(previous);
});

final therapiesInRangeProvider = FutureProvider.autoDispose((ref) {
  final range = ref.watch(insightsDateRangeProvider);
  return ref.watch(therapyRepositoryProvider).getRange(range.start, range.end);
});

final calisthenicsInRangeProvider = FutureProvider.autoDispose((ref) {
  final range = ref.watch(insightsDateRangeProvider);
  return ref.watch(calisthenicsRepositoryProvider).getRange(range.start, range.end);
});

final sorenessChecksInRangeProvider = FutureProvider.autoDispose((ref) {
  final range = ref.watch(insightsDateRangeProvider);
  return ref.watch(sorenessCheckRepositoryProvider).getRange(range.start, range.end);
});

/// Which of Insights' sub-views is showing. In-memory only (survives tab
/// switches, not restarts) — a view preference, not data.
enum InsightsView { overview, trends, patterns, records }

final insightsViewProvider = StateProvider<InsightsView>((ref) => InsightsView.overview);

/// One "N days later" setting shared by every lagged pattern check (PEM,
/// HR exertion) and the PDF report, so the Patterns view has a single
/// control instead of one per chart.
final patternLagDaysProvider = StateProvider<int>((ref) => 1);

final pemResultProvider = FutureProvider.autoDispose<PemResult>((ref) {
  final range = ref.watch(insightsDateRangeProvider);
  final lag = ref.watch(patternLagDaysProvider);
  return ref.watch(pemServiceProvider).analyze(range.start, range.end, lagDays: lag);
});

/// Zebras+ "your pattern over months", from the whole log regardless of
/// the Insights range. Null without the plan (nothing is computed).
final longTermPemProvider = FutureProvider.autoDispose<LongTermPemPattern?>((ref) async {
  if (!ref.watch(isPlusProvider)) return null;
  final logs = await ref.watch(dailyLogRepositoryProvider).getAll();
  return LongTermPemService.analyze(logs);
});

final comparisonMonthsProvider = StateProvider<int>((ref) => 3);

final comparisonTargetProvider =
    StateProvider<ComparisonTarget>((ref) => ComparisonTarget.previousPeriod);

/// Zebras+ "compare periods": (earlier, recent), both ending relative to
/// the selected day. Null without the plan (nothing is read).
final periodComparisonProvider =
    FutureProvider.autoDispose<({PeriodSummary earlier, PeriodSummary recent})?>((ref) async {
  if (!ref.watch(isPlusProvider)) return null;
  final endKey = ref.watch(selectedDateProvider);
  final months = ref.watch(comparisonMonthsProvider);
  final target = ref.watch(comparisonTargetProvider);
  final recent = PeriodComparisonService.recentPeriod(endKey, months);
  final earlier = PeriodComparisonService.earlierPeriod(endKey, months, target);
  final logs = await ref.watch(dailyLogRepositoryProvider).getRange(earlier.start, recent.end);
  return (
    earlier: PeriodComparisonService.summarize(earlier.start, earlier.end, logs),
    recent: PeriodComparisonService.summarize(recent.start, recent.end, logs),
  );
});

final hrExertionResultProvider = FutureProvider.autoDispose<HrExertionResult>((ref) {
  final range = ref.watch(insightsDateRangeProvider);
  final lag = ref.watch(patternLagDaysProvider);
  return ref.watch(hrExertionServiceProvider).analyze(range.start, range.end, lagDays: lag);
});

final weatherCorrelationProvider = FutureProvider.autoDispose<WeatherCorrelation?>((ref) async {
  final settings = await ref.watch(settingsSnapshotProvider.future);
  if (!settings.hasLocation) return null;
  final range = ref.watch(insightsDateRangeProvider);
  return ref.watch(weatherServiceProvider).correlateWithBodyScore(
        settings.locationLat!,
        settings.locationLon!,
        range.start,
        range.end,
      );
});

DateRange _calendarMonthOf(String date) {
  final d = dateFromKey(date);
  final start = DateTime(d.year, d.month, 1);
  final end = DateTime(d.year, d.month + 1, 0);
  return DateRange(dateKey(start), dateKey(end));
}

final monthChapterProvider =
    FutureProvider.autoDispose.family((ref, AppLocalizations l10n) async {
  final selected = ref.watch(selectedDateProvider);
  final monthRange = _calendarMonthOf(selected);
  final logs = await ref.watch(dailyLogRepositoryProvider).getRange(monthRange.start, monthRange.end);
  final activities =
      await ref.watch(activityRepositoryProvider).getRange(monthRange.start, monthRange.end);
  final calisthenics =
      await ref.watch(calisthenicsRepositoryProvider).getRange(monthRange.start, monthRange.end);
  final therapies =
      await ref.watch(therapyRepositoryProvider).getRange(monthRange.start, monthRange.end);
  return ref.watch(monthChapterServiceProvider).build(
        l10n: l10n,
        monthLogs: logs,
        activityCount: activities.length,
        calisthenicsCount: calisthenics.length,
        therapyCount: therapies.length,
      );
});
