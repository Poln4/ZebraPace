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
}
