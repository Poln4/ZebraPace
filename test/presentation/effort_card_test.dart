import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebrapace_app/data/db/app_database.dart';
import 'package:zebrapace_app/data/repositories/activity_repository.dart';
import 'package:zebrapace_app/domain/models/activity.dart';
import 'package:zebrapace_app/l10n/app_localizations.dart';
import 'package:zebrapace_app/presentation/screens/insights/widgets/insights_range.dart';
import 'package:zebrapace_app/presentation/screens/insights/widgets/mets_summary_widget.dart';
import 'package:zebrapace_app/providers/app_providers.dart';

Future<void> _pump(WidgetTester tester, Locale locale,
    List<(String date, int min, double mets)> workouts) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.runAsync(() async {
    final repo = ActivityRepository(db);
    var i = 0;
    for (final (date, min, mets) in workouts) {
      await repo.insert(
        date: date,
        activityName: 'Workout',
        durationMin: min,
        source: ActivitySource.healthkit,
        healthkitUuid: 'w${i++}',
        metsAvg: mets,
        activeEnergyKcal: 100,
      );
    }
  });
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      effectiveInsightsRangeOptionProvider.overrideWithValue(InsightsRangeOption.fourteenDays),
      insightsDateRangeProvider.overrideWithValue(const DateRange('2026-12-07', '2026-12-20')),
    ],
    child: CupertinoApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CupertinoPageScaffold(child: SingleChildScrollView(child: MetsSummaryWidget())),
    ),
  ));
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

Future<void> _tearDown(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
}

void main() {
  testWidgets('says the usual effort, minutes per level and the change in plain words',
      (tester) async {
    await _pump(tester, const Locale('en'), [
      ('2026-12-10', 40, 3.5), // moderate
      ('2026-12-15', 30, 3.5), // moderate
      ('2026-12-18', 20, 2.5), // light
      ('2026-11-30', 30, 3.5), // previous 14 days: much less
    ]);
    expect(find.text('❤️‍🔥 How hard your workouts were'), findsOneWidget);
    expect(find.text('Mostly moderate effort'), findsOneWidget);
    expect(find.text('3 workouts · 1 h 30 min'), findsOneWidget);
    expect(find.text('1 h 10 min'), findsOneWidget); // moderate row
    expect(find.text('20 min'), findsOneWidget); // light row
    expect(find.text('0 min'), findsOneWidget); // vigorous row
    expect(find.text('More effort than the 14 days before.'), findsOneWidget);
    expect(find.textContaining('1 MET is sitting still'), findsOneWidget);
    expect(find.textContaining('MET-minutes'), findsOneWidget);
    await _tearDown(tester);
  });

  testWidgets('Spanish reads naturally', (tester) async {
    await _pump(tester, const Locale('es'), [('2026-12-10', 30, 2.5)]);
    expect(find.text('Mayormente esfuerzo ligero'), findsOneWidget);
    expect(find.text('1 entrenamiento · 30 min'), findsOneWidget);
    await _tearDown(tester);
  });

  testWidgets('Chinese reads naturally', (tester) async {
    await _pump(tester, const Locale('zh'), [('2026-12-10', 30, 2.5)]);
    expect(find.text('大多是輕度強度'), findsOneWidget);
    expect(find.text('1 次運動 · 30 分鐘'), findsOneWidget);
    await _tearDown(tester);
  });
}
