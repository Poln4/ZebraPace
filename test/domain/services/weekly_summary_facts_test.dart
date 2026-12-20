import 'package:flutter_test/flutter_test.dart';
import 'package:zebrapace_app/core/constants/enums.dart';
import 'package:zebrapace_app/data/plus/ai_generate_service.dart';
import 'package:zebrapace_app/domain/models/activity.dart';
import 'package:zebrapace_app/domain/models/daily_log.dart';
import 'package:zebrapace_app/domain/models/soreness_check.dart';
import 'package:zebrapace_app/domain/services/weekly_summary_facts.dart';

String _build({List<DailyLog> logs = const [], List<Activity> activities = const [], List<SorenessCheck> checks = const []}) =>
    WeeklySummaryFacts.build(
      endKey: '2026-12-03',
      logs: logs,
      sorenessChecks: checks,
      activities: activities,
      calisthenics: const [],
      therapies: const [],
      exerciseLabel: (c) => c.exercise.name,
    );

void main() {
  group('WeeklySummaryFacts', () {
    test('window is the 7 days ending on the selected day', () {
      expect(WeeklySummaryFacts.window('2026-12-03'), (start: '2026-11-27', end: '2026-12-03'));
    });

    test('one line per day, unlogged days say so, values in plain words', () {
      final text = _build(logs: const [
        DailyLog(id: 'a', date: '2026-12-01', steps: 4100, bodyFeeling: BodyFeeling.achy,
            mentalState: MentalState.good, sleepHours: 7.5, restingHeartRate: 62),
        DailyLog(id: 'b', date: '2026-12-02', isRestDay: true),
        DailyLog(id: 'c', date: '2026-11-20', steps: 99999), // outside the week
      ]);
      expect(text, contains('Week: 2026-11-27 to 2026-12-03 (7 days, 2 logged).'));
      expect(text, contains('2026-12-01: 4100 steps; body 2/5; mental 4/5; sleep 7.5 h; resting heart rate 62 bpm.'));
      expect(text, contains('2026-12-02: rest day.'));
      expect(text, contains('2026-11-27: not logged.'));
      expect(text, contains('Rest days: 1. Flare days: 0.'));
      expect(text, contains('Average steps on days with steps: 4100.'));
      expect(text, isNot(contains('99999')));
    });

    test('soreness checks are described, not coded', () {
      final text = _build(checks: const [
        SorenessCheck(id: 's', date: '2026-12-02', onset: SorenessOnset.oneDayAfter,
            spread: SorenessSpread.widespread, trend: SorenessTrend.worse,
            verdict: 'possible_crash', verdictLabel: '🌩️ x'),
      ]);
      expect(text, contains('Soreness checks: 2026-12-02 looked like a possible crash.'));
      expect(text, isNot(contains('🌩')));
    });

    test('sessions are listed once each and capped', () {
      final text = _build(activities: [
        for (var i = 0; i < 40; i++)
          Activity(id: '$i', date: '2026-12-01', activityName: 'Walk $i', durationMin: 10),
        const Activity(id: 'dup', date: '2026-12-01', activityName: 'Walk 0', durationMin: 10),
      ]);
      expect(text, contains('and 10 more.'));
      expect(text.length, lessThan(WeeklySummaryFacts.maxChars));
    });

    test('an empty week still makes valid facts', () {
      final text = _build();
      expect(text, contains('(7 days, 0 logged)'));
      expect(text, contains('Sessions: none logged.'));
      expect(text, contains('Soreness checks: none.'));
    });
  });

  group('AiGenerateService.parse', () {
    test('a free summary', () {
      final r = AiGenerateService.parse(200, {
        'text': ' Hola. ',
        'free': true,
        'balance': null,
        'next_free_at': '2026-12-07T00:00:00.000Z',
      });
      expect(r, isA<AiText>());
      r as AiText;
      expect(r.text, 'Hola.');
      expect(r.free, isTrue);
      expect(r.nextFreeAt, DateTime.utc(2026, 12, 7));
    });

    test('a paid summary carries the balance', () {
      final r = AiGenerateService.parse(200, {'text': 'x', 'free': false, 'balance': 4}) as AiText;
      expect(r.free, isFalse);
      expect(r.balance, 4);
    });

    test('errors map to clear failures', () {
      expect(AiGenerateService.parse(402, {'error': 'no_credits', 'next_free_at': '2026-12-07T00:00:00Z'}),
          isA<AiNoCredits>());
      expect((AiGenerateService.parse(401, null) as AiError).failure, AiFailure.signedOut);
      expect((AiGenerateService.parse(422, {}) as AiError).failure, AiFailure.refused);
      expect((AiGenerateService.parse(503, {}) as AiError).failure, AiFailure.busy);
      expect((AiGenerateService.parse(500, 'oops') as AiError).failure, AiFailure.failed);
      expect((AiGenerateService.parse(200, {'text': '  '}) as AiError).failure, AiFailure.failed);
    });
  });

  group('digest for the on-device model', () {
    // The sample week also used to try the real model (2026-12-04).
    const logs = [
      DailyLog(id: '1', date: '2026-11-28', steps: 3120, bodyFeeling: BodyFeeling.manageable,
          mentalState: MentalState.good, sleepHours: 7.5, restingHeartRate: 64),
      DailyLog(id: '2', date: '2026-11-29', isRestDay: true, steps: 980, bodyFeeling: BodyFeeling.achy,
          mentalState: MentalState.okay, sleepHours: 9),
      DailyLog(id: '3', date: '2026-11-30', steps: 4410, bodyFeeling: BodyFeeling.manageable,
          mentalState: MentalState.okay, sleepHours: 6.5, restingHeartRate: 66),
      DailyLog(id: '4', date: '2026-12-01', steps: 5230, bodyFeeling: BodyFeeling.achy,
          mentalState: MentalState.low, sleepHours: 6, restingHeartRate: 71),
      DailyLog(id: '5', date: '2026-12-02', isFlareDay: true, steps: 640, bodyFeeling: BodyFeeling.severe,
          mentalState: MentalState.low, sleepHours: 10),
      DailyLog(id: '6', date: '2026-12-04', steps: 2100, bodyFeeling: BodyFeeling.manageable,
          mentalState: MentalState.good, sleepHours: 8, restingHeartRate: 65),
    ];
    String digest() => WeeklySummaryFacts.digest(
          endKey: '2026-12-04',
          logs: logs,
          sorenessChecks: const [
            SorenessCheck(id: 's', date: '2026-12-02', onset: SorenessOnset.oneDayAfter,
                spread: SorenessSpread.widespread, trend: SorenessTrend.worse,
                verdict: 'possible_crash', verdictLabel: 'x'),
          ],
          activities: const [
            Activity(id: 'a', date: '2026-11-28', activityName: 'Physio', durationMin: 45),
            Activity(id: 'b', date: '2026-11-30', activityName: 'Walking', durationMin: 20),
          ],
          calisthenics: const [],
          therapies: const [],
          exerciseLabel: (c) => c.exercise.name,
        );

    test('counts, ranges and feelings in words; weekdays, not dates', () {
      expect(
        digest(),
        'Days logged: 6 of 7.\n'
        'Rest days: 1 (Sunday).\n'
        'Flare days: 1 (Wednesday).\n'
        'Steps: the busiest day was Tuesday and the quietest was Wednesday; about 2747 a day on days with steps.\n'
        'How the body felt: mostly hard; hardest on Wednesday.\n'
        'Mood: mostly manageable; hardest on Tuesday and Wednesday.\n'
        'Sleep: between 6 and 10 hours a night.\n'
        'Sessions: Physio, Walking.\n'
        'Soreness check: looked like a possible crash on Wednesday.',
      );
    });

    test('an empty week says only that', () {
      expect(
        WeeklySummaryFacts.digest(endKey: '2026-12-04', logs: const [], sorenessChecks: const [],
            activities: const [], calisthenics: const [], therapies: const [], exerciseLabel: (c) => ''),
        'Days logged: 0 of 7.',
      );
    });
  });
}
