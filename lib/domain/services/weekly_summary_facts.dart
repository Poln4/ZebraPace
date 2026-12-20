import '../../core/utils/date_utils.dart';
import '../models/activity.dart';
import '../models/calisthenics_set.dart';
import '../models/daily_log.dart';
import '../models/soreness_check.dart';
import '../models/therapy.dart';

/// The facts the AI weekly summary is written from: the last 7 days of the
/// person's own log, as plain lines. This exact text is what leaves the
/// phone (the card shows it before sending), so it holds only what's needed
/// — no name, no notes, no account details. The server owns the
/// instructions (ai-generate, task zebrapace_weekly); this is data only.
class WeeklySummaryFacts {
  WeeklySummaryFacts._();

  static const days = 7;

  /// Same cap as the server's MAX_FACTS_CHARS.
  static const maxChars = 6000;

  /// Session entries listed; the rest are counted.
  static const maxSessions = 30;

  /// The 7-day window ending on [endKey] (inclusive).
  static ({String start, String end}) window(String endKey) {
    final end = dateFromKey(endKey);
    return (start: dateKey(DateTime(end.year, end.month, end.day - (days - 1))), end: endKey);
  }

  /// [exerciseLabel] names a calisthenics exercise (in English is fine: the
  /// model writes in the requested language).
  static String build({
    required String endKey,
    required List<DailyLog> logs,
    required List<SorenessCheck> sorenessChecks,
    required List<Activity> activities,
    required List<CalisthenicsSet> calisthenics,
    required List<Therapy> therapies,
    required String Function(CalisthenicsSet) exerciseLabel,
  }) {
    final w = window(endKey);
    bool inWindow(String d) => d.compareTo(w.start) >= 0 && d.compareTo(w.end) <= 0;
    final byDate = {
      for (final l in logs)
        if (inWindow(l.date)) l.date: l,
    };

    final lines = <String>[
      'Week: ${w.start} to ${w.end} ($days days, ${byDate.length} logged).',
      'Scores: body and mental state from 1 (hardest) to 5 (best).',
    ];

    for (final date in dateKeysBetween(w.start, w.end)) {
      final l = byDate[date];
      if (l == null) {
        lines.add('$date: not logged.');
        continue;
      }
      final parts = <String>[
        if (l.isRestDay) 'rest day',
        if (l.isFlareDay) 'flare day',
        if (l.steps > 0) '${l.steps} steps',
        if (l.bodyFeeling != null) 'body ${l.bodyFeeling!.score}/5',
        if (l.mentalState != null) 'mental ${l.mentalState!.score}/5',
        if (l.sleepHours != null) 'sleep ${_num(l.sleepHours!)} h',
        if (l.restingHeartRate != null) 'resting heart rate ${l.restingHeartRate} bpm',
      ];
      lines.add('$date: ${parts.isEmpty ? 'logged, no values' : parts.join('; ')}.');
    }

    final logged = byDate.values;
    final active = logged.where((l) => l.steps > 0).map((l) => l.steps).toList();
    lines.add(
      'Rest days: ${logged.where((l) => l.isRestDay).length}. '
      'Flare days: ${logged.where((l) => l.isFlareDay).length}.',
    );
    if (active.isNotEmpty) {
      lines.add(
        'Average steps on days with steps: '
        '${(active.reduce((a, b) => a + b) / active.length).round()}.',
      );
    }

    final sessions = <String>[
      for (final a in activities.where((a) => inWindow(a.date))) '${a.date} ${a.activityName} (${a.durationMin} min)',
      for (final c in calisthenics.where((c) => inWindow(c.date))) '${c.date} ${exerciseLabel(c)}',
      for (final t in therapies.where((t) => inWindow(t.date))) '${t.date} ${t.therapyName} (${t.durationMin} min)',
    ]..sort();
    final unique = sessions.toSet().toList();
    if (unique.isEmpty) {
      lines.add('Sessions: none logged.');
    } else {
      final shown = unique.take(maxSessions).join('; ');
      final more = unique.length - maxSessions;
      lines.add('Sessions: $shown${more > 0 ? '; and $more more' : ''}.');
    }

    final checks = sorenessChecks.where((c) => inWindow(c.date)).toList()..sort((a, b) => a.date.compareTo(b.date));
    if (checks.isEmpty) {
      lines.add('Soreness checks: none.');
    } else {
      lines.add('Soreness checks: ${checks.map((c) => '${c.date} ${_verdict(c.verdict)}').join('; ')}.');
    }

    // 7 short day lines plus capped lists stay far below maxChars, so the
    // text is never cut mid-line.
    return lines.join('\n');
  }

  /// The same week, pre-digested for the small on-device model: counts,
  /// ranges and feelings in words instead of seven rows of numbers, which
  /// it would otherwise list back or misread. Few numbers, so few to get
  /// wrong. The cloud version gets the full lines from [build].
  static String digest({
    required String endKey,
    required List<DailyLog> logs,
    required List<SorenessCheck> sorenessChecks,
    required List<Activity> activities,
    required List<CalisthenicsSet> calisthenics,
    required List<Therapy> therapies,
    required String Function(CalisthenicsSet) exerciseLabel,
  }) {
    final w = window(endKey);
    bool inWindow(String d) => d.compareTo(w.start) >= 0 && d.compareTo(w.end) <= 0;
    final logged = [
      for (final l in logs)
        if (inWindow(l.date)) l,
    ]..sort((a, b) => a.date.compareTo(b.date));
    String day(String key) => _weekdays[dateFromKey(key).weekday - 1];

    final lines = <String>['Days logged: ${logged.length} of $days.'];
    if (logged.isEmpty) return lines.join('\n');

    final rest = logged.where((l) => l.isRestDay).map((l) => day(l.date)).toList();
    final flare = logged.where((l) => l.isFlareDay).map((l) => day(l.date)).toList();
    lines.add(rest.isEmpty ? 'Rest days: none.' : 'Rest days: ${rest.length} (${rest.join(', ')}).');
    lines.add(flare.isEmpty ? 'Flare days: none.' : 'Flare days: ${flare.length} (${flare.join(', ')}).');

    final steps = [
      for (final l in logged)
        if (l.steps > 0) l,
    ];
    if (steps.isNotEmpty) {
      steps.sort((a, b) => a.steps.compareTo(b.steps));
      final avg = (steps.map((l) => l.steps).reduce((a, b) => a + b) / steps.length).round();
      lines.add(
        'Steps: the busiest day was ${day(steps.last.date)} and the quietest was ${day(steps.first.date)}; '
        'about $avg a day on days with steps.',
      );
    }

    String? feeling(String what, List<int> scores, List<String> lowDays) {
      if (scores.isEmpty) return null;
      final avg = scores.reduce((a, b) => a + b) / scores.length;
      final word = avg <= 1.5
          ? 'very hard'
          : avg <= 2.5
          ? 'hard'
          : avg <= 3.5
          ? 'manageable'
          : avg <= 4.5
          ? 'good'
          : 'very good';
      final hardest = lowDays.isEmpty ? '' : '; hardest on ${lowDays.join(' and ')}';
      return '$what: mostly $word$hardest.';
    }

    List<String> lowest(int? Function(DailyLog) score) {
      final scored = [
        for (final l in logged)
          if (score(l) != null) l,
      ];
      if (scored.isEmpty) return const [];
      final min = scored.map((l) => score(l)!).reduce((a, b) => a < b ? a : b);
      if (min >= 3) return const [];
      return [
        for (final l in scored)
          if (score(l) == min) day(l.date),
      ];
    }

    final body = feeling('How the body felt', [
      for (final l in logged)
        if (l.bodyFeeling != null) l.bodyFeeling!.score,
    ], lowest((l) => l.bodyFeeling?.score));
    final mood = feeling('Mood', [
      for (final l in logged)
        if (l.mentalState != null) l.mentalState!.score,
    ], lowest((l) => l.mentalState?.score));
    if (body != null) lines.add(body);
    if (mood != null) lines.add(mood);

    final sleep = [
      for (final l in logged)
        if (l.sleepHours != null) l.sleepHours!,
    ]..sort();
    if (sleep.isNotEmpty) {
      lines.add(
        sleep.first == sleep.last
            ? 'Sleep: about ${_num(sleep.first)} hours a night.'
            : 'Sleep: between ${_num(sleep.first)} and ${_num(sleep.last)} hours a night.',
      );
    }

    final names = <String>{
      for (final a in activities.where((a) => inWindow(a.date))) a.activityName,
      for (final c in calisthenics.where((c) => inWindow(c.date))) exerciseLabel(c),
      for (final t in therapies.where((t) => inWindow(t.date))) t.therapyName,
    }.toList();
    if (names.isNotEmpty) {
      final shown = names.take(8).join(', ');
      lines.add('Sessions: $shown${names.length > 8 ? ', and more' : ''}.');
    }

    final crash = [
      for (final c in sorenessChecks.where((c) => inWindow(c.date) && c.verdict == 'possible_crash')) day(c.date),
    ];
    if (crash.isNotEmpty) {
      lines.add('Soreness check: looked like a possible crash on ${crash.join(' and ')}.');
    }
    return lines.join('\n');
  }

  static const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  static String _verdict(String key) => switch (key) {
    'possible_crash' => 'looked like a possible crash',
    'likely_doms' => 'looked like ordinary muscle soreness',
    _ => 'no clear pattern',
  };

  static String _num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
