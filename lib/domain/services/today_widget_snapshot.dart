import 'dart:convert';

/// What the home-screen / Lock Screen widget shows: today's steps against
/// the pacing envelope. Built here so every rule stays in Dart; the native
/// widgets only draw it. Labels arrive translated, so the widgets need no
/// localization of their own.
enum TodayWidgetStatus { noEnvelope, restDay, flareDay, pastCaution, goalReached, underGoal }

class TodayWidgetSnapshot {
  const TodayWidgetSnapshot({
    required this.date,
    required this.steps,
    required this.goalSteps,
    required this.cautionSteps,
    required this.status,
    required this.updatedAt,
  });

  final String date;
  final int steps;
  final int goalSteps;
  final int cautionSteps;
  final TodayWidgetStatus status;
  final DateTime updatedAt;

  /// Rest/Flare first (the day itself says what matters), then the caution
  /// line, then the goal. No envelope yet (under a week of steps) means
  /// steps are shown without markers or a verdict.
  static TodayWidgetStatus statusFor({
    required int steps,
    required int goalSteps,
    required int cautionSteps,
    required bool hasEnvelope,
    required bool restDay,
    required bool flareDay,
  }) {
    if (flareDay) return TodayWidgetStatus.flareDay;
    if (restDay) return TodayWidgetStatus.restDay;
    if (!hasEnvelope || goalSteps <= 0) return TodayWidgetStatus.noEnvelope;
    if (cautionSteps > 0 && steps > cautionSteps) return TodayWidgetStatus.pastCaution;
    if (steps >= goalSteps) return TodayWidgetStatus.goalReached;
    return TodayWidgetStatus.underGoal;
  }

  /// [labels] holds the translated strings: title, stepsUnit, goal,
  /// caution, updated, and one per [TodayWidgetStatus] name.
  String toJson(Map<String, String> labels) => jsonEncode({
        'date': date,
        'steps': steps,
        'goalSteps': goalSteps,
        'cautionSteps': cautionSteps,
        'status': status.name,
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        'labels': labels,
      });
}
