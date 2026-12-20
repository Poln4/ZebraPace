import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:zebrapace_app/core/constants/defaults.dart';
import 'package:zebrapace_app/data/db/app_database.dart';
import 'package:zebrapace_app/domain/models/detected_workout.dart';
import 'package:zebrapace_app/l10n/app_localizations.dart';
import 'package:zebrapace_app/presentation/screens/movement/widgets/healthkit_workout_suggestions.dart';
import 'package:zebrapace_app/providers/app_providers.dart';

const _date = '2026-12-20';

DetectedWorkout _workout(HealthWorkoutActivityType type) => DetectedWorkout(
      healthkitUuid: 'w-1',
      activityType: type,
      start: DateTime(2026, 12, 20, 9),
      end: DateTime(2026, 12, 20, 9, 30),
      activeEnergyKcal: 120,
      heartRateMinBpm: 95,
      heartRateMaxBpm: 140,
    );

Future<AppDatabase> _pump(WidgetTester tester, HealthWorkoutActivityType type,
    {String? remembered}) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  if (remembered != null) {
    await tester.runAsync(() async {
      await db.into(db.settings).insertOnConflictUpdate(SettingsCompanion.insert(
            key: SettingsKeys.workoutAsCalisthenics,
            value: remembered,
            updatedAt: const Value('2026-12-20T00:00:00Z'),
          ));
    });
  }
  final workout = _workout(type);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      selectedDateProvider.overrideWith((ref) => _date),
      healthKitEnabledProvider.overrideWith((ref) async => true),
      // Like the real provider: gone once added to Activities.
      detectedWorkoutsProvider.overrideWith((ref, date) async {
        final imported =
            await ref.read(activityRepositoryProvider).isHealthkitWorkoutImported('w-1');
        return imported ? const [] : [workout];
      }),
    ],
    child: CupertinoApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CupertinoPageScaffold(
          child: SingleChildScrollView(child: HealthKitWorkoutSuggestions())),
    ),
  ));
  await tester.pumpAndSettle();
  return db;
}

Future<void> _tearDown(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
}

void main() {
  test('strength-style workouts count as strength; cardio does not', () {
    expect(_workout(HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING).isStrength, isTrue);
    expect(_workout(HealthWorkoutActivityType.FUNCTIONAL_STRENGTH_TRAINING).isStrength, isTrue);
    expect(_workout(HealthWorkoutActivityType.CALISTHENICS).isStrength, isTrue);
    expect(_workout(HealthWorkoutActivityType.WALKING).isStrength, isFalse);
  });

  testWidgets('a walk has no calisthenics switch', (tester) async {
    await _pump(tester, HealthWorkoutActivityType.WALKING);
    expect(find.text('Detected: Walking'), findsOneWidget);
    expect(find.text('Also log as calisthenics'), findsNothing);
    await _tearDown(tester);
  });

  testWidgets('strength workout: switch off by default, Add only adds the activity',
      (tester) async {
    final db = await _pump(tester, HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING);
    expect(find.text('Also log as calisthenics'), findsOneWidget);
    expect(tester.widget<CupertinoSwitch>(find.byType(CupertinoSwitch)).value, isFalse);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Log calisthenics'), findsNothing);
    expect(find.textContaining('Detected:'), findsNothing);
    final activities = await tester.runAsync(() => db.select(db.activities).get());
    expect(activities, hasLength(1));
    await _tearDown(tester);
  });

  testWidgets('switch on: Add opens the calisthenics form with the workout heart rate',
      (tester) async {
    final db = await _pump(tester, HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING);
    await tester.tap(find.byType(CupertinoSwitch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Log calisthenics'), findsOneWidget);
    expect(find.text('🤸 Hybrid Calisthenics'), findsOneWidget);
    final hrFields = tester
        .widgetList<CupertinoTextField>(find.byType(CupertinoTextField))
        .map((f) => f.controller?.text)
        .toList();
    expect(hrFields, containsAllInOrder(['95', '140']));

    final remembered = await tester.runAsync(() => (db.select(db.settings)
          ..where((t) => t.key.equals(SettingsKeys.workoutAsCalisthenics)))
        .getSingle());
    expect(remembered!.value, '1');

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Log calisthenics'), findsNothing);
    expect(find.textContaining('Detected:'), findsNothing);
    await _tearDown(tester);
  });

  testWidgets('the switch remembers the last choice', (tester) async {
    await _pump(tester, HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING, remembered: '1');
    expect(tester.widget<CupertinoSwitch>(find.byType(CupertinoSwitch)).value, isTrue);
    await _tearDown(tester);
  });
}
