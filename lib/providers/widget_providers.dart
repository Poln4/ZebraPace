import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/date_utils.dart';
import '../data/widget/today_widget_bridge.dart';
import '../domain/services/readiness_service.dart';
import '../domain/services/today_widget_snapshot.dart';
import '../l10n/app_localizations.dart';
import 'app_providers.dart';
import 'locale_providers.dart';
import 'reminder_providers.dart' show reminderLocalizations;

final todayWidgetBridgeProvider = Provider<TodayWidgetBridge>((ref) => TodayWidgetBridge());

/// Today's steps and envelope, kept in the home-screen and Lock Screen
/// widgets. Watched from AppShell; re-runs when today's log changes (steps
/// synced from Health, Rest/Flare marked) or the settings do. The native
/// pacing-alert checks refresh the step count in between when alerts are on.
final todayWidgetSyncProvider = FutureProvider<void>((ref) async {
  if (!TodayWidgetBridge.supported) return;
  final today = todayKey();
  final logs = await ref.watch(_todayLogProvider(today).future);
  final log = logs.isEmpty ? null : logs.first;
  final settings = await ref.watch(settingsSnapshotProvider.future);
  final pacing = ref.read(pacingServiceProvider);
  final base = await pacing.evaluateForDate(
    today,
    growthGoalPct: settings.growthGoalPct,
    cautionPct: settings.cautionPct,
  );
  ReadinessResult readiness;
  try {
    readiness = await ref.watch(readinessProvider(today).future);
  } catch (_) {
    readiness = ReadinessResult.unknown;
  }
  final todays = pacing.applyReadiness(base, readiness, cautionPct: settings.cautionPct);
  final steps = log?.steps ?? 0;
  final snapshot = TodayWidgetSnapshot(
    date: today,
    steps: steps,
    goalSteps: todays.goalSteps,
    cautionSteps: todays.cautionSteps,
    status: TodayWidgetSnapshot.statusFor(
      steps: steps,
      goalSteps: todays.goalSteps,
      cautionSteps: todays.cautionSteps,
      hasEnvelope: base.hasBaseline,
      restDay: log?.isRestDay ?? false,
      flareDay: log?.isFlareDay ?? false,
    ),
    updatedAt: DateTime.now(),
  );
  final l10n = reminderLocalizations(ref.watch(localeProvider));
  await ref.read(todayWidgetBridgeProvider).update(snapshot.toJson(todayWidgetLabels(l10n)));
});

final _todayLogProvider = StreamProvider.family((ref, String date) {
  return ref.watch(dailyLogRepositoryProvider).watchRange(date, date);
});

Map<String, String> todayWidgetLabels(AppLocalizations l10n) => {
      'title': l10n.widgetTitle,
      'stepsUnit': l10n.widgetStepsUnit,
      'goal': l10n.widgetGoal,
      'caution': l10n.widgetCaution,
      'updated': l10n.widgetUpdated,
      TodayWidgetStatus.noEnvelope.name: l10n.widgetStatusNoEnvelope,
      TodayWidgetStatus.restDay.name: l10n.widgetStatusRestDay,
      TodayWidgetStatus.flareDay.name: l10n.widgetStatusFlareDay,
      TodayWidgetStatus.pastCaution.name: l10n.widgetStatusPastCaution,
      TodayWidgetStatus.goalReached.name: l10n.widgetStatusGoalReached,
      TodayWidgetStatus.underGoal.name: l10n.widgetStatusUnderGoal,
    };
