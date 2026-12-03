import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zebrapace_app/domain/services/today_widget_snapshot.dart';
import 'package:zebrapace_app/l10n/app_localizations.dart';
import 'package:zebrapace_app/providers/widget_providers.dart';
import 'package:flutter/widgets.dart';

TodayWidgetStatus _status(int steps, {bool envelope = true, bool rest = false, bool flare = false}) =>
    TodayWidgetSnapshot.statusFor(
      steps: steps,
      goalSteps: 4000,
      cautionSteps: 5000,
      hasEnvelope: envelope,
      restDay: rest,
      flareDay: flare,
    );

void main() {
  test('under goal, goal reached, past caution', () {
    expect(_status(3999), TodayWidgetStatus.underGoal);
    expect(_status(4000), TodayWidgetStatus.goalReached);
    expect(_status(5000), TodayWidgetStatus.goalReached); // at the line is not past it
    expect(_status(5001), TodayWidgetStatus.pastCaution);
  });

  test('the day itself comes first: flare, then rest, whatever the steps', () {
    expect(_status(9000, flare: true, rest: true), TodayWidgetStatus.flareDay);
    expect(_status(9000, rest: true), TodayWidgetStatus.restDay);
  });

  test('no envelope yet: steps without a verdict', () {
    expect(_status(9000, envelope: false), TodayWidgetStatus.noEnvelope);
  });

  test('JSON carries a translated label for every status', () {
    for (final lang in ['en', 'es', 'zh']) {
      final labels = todayWidgetLabels(lookupAppLocalizations(Locale(lang)));
      for (final s in TodayWidgetStatus.values) {
        expect(labels[s.name], isNotEmpty, reason: '$lang ${s.name}');
      }
      final json = jsonDecode(TodayWidgetSnapshot(
        date: '2026-12-04',
        steps: 4120,
        goalSteps: 4000,
        cautionSteps: 5000,
        status: TodayWidgetStatus.goalReached,
        updatedAt: DateTime.utc(2026, 12, 4, 15),
      ).toJson(labels)) as Map<String, dynamic>;
      expect(json['steps'], 4120);
      expect(json['status'], 'goalReached');
      expect((json['labels'] as Map)['goalReached'], labels['goalReached']);
    }
  });
}
