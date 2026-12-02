import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebrapace_app/l10n/app_localizations.dart';
import 'package:zebrapace_app/presentation/screens/settings/plus_section.dart';
import 'package:zebrapace_app/providers/plus_providers.dart';

void main() {
  testWidgets('preview: says the features are free and where they are; no purchase buttons',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [plusPreviewProvider.overrideWithValue(true)],
      child: CupertinoApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CupertinoPageScaffold(child: SingleChildScrollView(child: PlusSection())),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('every Zebras+ feature is free'), findsOneWidget);
    expect(find.textContaining('Records → Physio report'), findsOneWidget);
    expect(find.text('See Zebras+'), findsNothing);
    expect(find.text('Restore purchases'), findsNothing);
    expect(find.text('Manage subscription'), findsNothing);
    // App Store guideline 2.2: no beta/trial wording in what reviewers see.
    expect(find.textContaining(RegExp('test|beta|trial', caseSensitive: false)), findsNothing);
  });
}
