import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:zebrapace_app/data/ai/on_device_ai.dart';
import 'package:zebrapace_app/data/db/app_database.dart';
import 'package:zebrapace_app/l10n/app_localizations.dart';
import 'package:zebrapace_app/presentation/screens/insights/widgets/weekly_summary_card.dart';
import 'package:zebrapace_app/providers/ai_providers.dart';
import 'package:zebrapace_app/providers/app_providers.dart';

/// Records what the model would be given and answers in turn.
class _FakeAi extends OnDeviceAi {
  _FakeAi(this.status, this.answers) : super(isIOS: true);

  final OnDeviceAiAvailability status;
  final List<OnDeviceAiResult> answers;
  final calls = <Map<String, String>>[];

  @override
  Future<OnDeviceAiAvailability> availability(String language) async => status;

  @override
  Future<OnDeviceAiResult> write({
    required String instructions,
    required String prompt,
    required String language,
  }) async {
    calls.add({'instructions': instructions, 'prompt': prompt, 'language': language});
    return answers[(calls.length - 1).clamp(0, answers.length - 1)];
  }
}

Future<_FakeAi> _pump(
  WidgetTester tester, {
  OnDeviceAiAvailability status = OnDeviceAiAvailability.available,
  List<OnDeviceAiResult> answers = const [OnDeviceAiError(OnDeviceAiFailure.failed)],
}) async {
  final ai = _FakeAi(status, answers);
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      onDeviceAiProvider.overrideWithValue(ai),
      selectedDateProvider.overrideWith((ref) => '2026-12-03'),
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
      home: const CupertinoPageScaffold(child: SingleChildScrollView(child: WeeklySummaryCard())),
    ),
  ));
  await tester.pumpAndSettle();
  return ai;
}

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  testWidgets('not offered where the model can\'t run (Android, web, older iPhones)', (tester) async {
    await _pump(tester, status: OnDeviceAiAvailability.unsupported);
    expect(find.text('✍️ Your week in words'), findsNothing);
  });

  testWidgets('Apple Intelligence off: says how to turn it on, no button', (tester) async {
    await _pump(tester, status: OnDeviceAiAvailability.notEnabled);
    expect(find.textContaining('Turn on Apple Intelligence'), findsOneWidget);
    expect(find.text('Write my week'), findsNothing);
  });

  testWidgets('writes the week on the phone from the facts, with the shared rules', (tester) async {
    final ai = await _pump(tester, answers: const [OnDeviceAiText('You rested two days.')]);
    await tester.tap(find.text('Write my week'));
    await tester.pumpAndSettle();

    expect(ai.calls, hasLength(1));
    expect(ai.calls.single['language'], 'en');
    expect(ai.calls.single['prompt'], contains('Days logged: 0 of 7.'));
    expect(ai.calls.single['instructions'], contains('Never suggest doing more'));
    expect(find.text('You rested two days.'), findsOneWidget);
    expect(find.text('Write it again'), findsOneWidget);
  });

  testWidgets('a draft with a made-up number is written again, then never shown', (tester) async {
    final ai = await _pump(tester, answers: const [OnDeviceAiText('You walked 12345 steps.')]);
    await tester.tap(find.text('Write my week'));
    await tester.pumpAndSettle();
    expect(ai.calls, hasLength(2));
    expect(find.textContaining('12345'), findsNothing);
    expect(find.textContaining("couldn't write this summary"), findsOneWidget);
  });

  testWidgets('"What does the AI read?" shows the exact lines, before anything is written', (tester) async {
    final ai = await _pump(tester);
    await tester.tap(find.text('What does the AI read?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Days logged: 0 of 7.'), findsOneWidget);
    expect(find.textContaining('nothing is sent anywhere'), findsOneWidget);
    expect(ai.calls, isEmpty);
  });
}
