import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zebrapace_app/data/db/app_database.dart';
import 'package:zebrapace_app/data/plus/ai_generate_service.dart';
import 'package:zebrapace_app/l10n/app_localizations.dart';
import 'package:zebrapace_app/presentation/screens/insights/widgets/weekly_summary_card.dart';
import 'package:zebrapace_app/providers/app_providers.dart';
import 'package:zebrapace_app/providers/cloud_sync_providers.dart';
import 'package:zebrapace_app/providers/plus_providers.dart';

/// Records what would be sent and answers with a canned result.
class _FakeAi implements AiGenerateService {
  _FakeAi(this.answer);

  final AiResult answer;
  final sent = <Map<String, String>>[];

  @override
  Future<AiResult> generate({required String task, required String language, required String facts}) async {
    sent.add({'task': task, 'language': language, 'facts': facts});
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _user = User(
  id: 'u1',
  appMetadata: {},
  userMetadata: {},
  aud: 'authenticated',
  createdAt: '2026-12-01T00:00:00Z',
);

Future<_FakeAi> _pump(WidgetTester tester, {required bool signedIn, required AiResult answer}) async {
  final ai = _FakeAi(answer);
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      cloudUserProvider.overrideWithValue(signedIn ? _user : null),
      aiGenerateServiceProvider.overrideWithValue(ai),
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

  testWidgets('signed out: explains why, no button', (tester) async {
    await _pump(tester, signedIn: false, answer: const AiError(AiFailure.failed));
    expect(find.textContaining('Sign in under Cloud sync'), findsOneWidget);
    expect(find.text('Write my week'), findsNothing);
  });

  testWidgets('writes the week: sends facts only, shows the text and the free note', (tester) async {
    final ai = await _pump(tester,
        signedIn: true,
        answer: AiText(text: 'You rested two days.', free: true, nextFreeAt: DateTime.utc(2026, 12, 7)));
    await tester.tap(find.text('Write my week'));
    await tester.pumpAndSettle();

    expect(ai.sent, hasLength(1));
    expect(ai.sent.single['task'], 'zebrapace_weekly');
    expect(ai.sent.single['language'], 'en');
    expect(ai.sent.single['facts'], startsWith('Week: 2026-11-27 to 2026-12-03'));
    expect(find.text('You rested two days.'), findsOneWidget);
    expect(find.textContaining('Free this week. Next free summary:'), findsOneWidget);
    expect(find.text('Write it again'), findsOneWidget);
  });

  testWidgets('no credits left: says when the next free one opens', (tester) async {
    await _pump(tester, signedIn: true, answer: AiNoCredits(nextFreeAt: DateTime.utc(2026, 12, 7)));
    await tester.tap(find.text('Write my week'));
    await tester.pumpAndSettle();
    expect(find.textContaining("This week's free summary is used"), findsOneWidget);
  });

  testWidgets('"What gets sent?" shows the exact lines before anything is sent', (tester) async {
    final ai = await _pump(tester, signedIn: true, answer: const AiError(AiFailure.failed));
    await tester.tap(find.text('What gets sent?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Week: 2026-11-27 to 2026-12-03'), findsOneWidget);
    expect(find.textContaining('Our server keeps nothing'), findsOneWidget);
    expect(ai.sent, isEmpty);
  });
}
