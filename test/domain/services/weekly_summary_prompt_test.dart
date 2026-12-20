import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebrapace_app/data/ai/on_device_ai.dart';
import 'package:zebrapace_app/domain/services/weekly_summary_prompt.dart';

void main() {
  test('same rules as the cloud version (logic.ts), word for word', () {
    final server = File('supabase/functions/ai-generate/logic.ts').readAsStringSync();
    // The shared rules come first, up to "- Write in …"; the on-device
    // extras follow it.
    final lines = WeeklySummaryPrompt.instructions('en').split('\n');
    final rules = lines
        .take(lines.indexWhere((l) => l.startsWith('- Write in')))
        .where((l) => l.startsWith('- '));
    expect(rules, hasLength(9));
    for (final rule in rules) {
      expect(server, contains(rule), reason: rule);
    }
  });

  test('language and the Spanish gender note', () {
    expect(WeeklySummaryPrompt.instructions('zh'), contains('Traditional Chinese (Taiwan)'));
    expect(WeeklySummaryPrompt.instructions('es'), contains('Avoid words that mark gender'));
    expect(WeeklySummaryPrompt.instructions('en'), isNot(contains('gender')));
  });

  group('numbers must come from the log', () {
    const facts = 'Week: 2026-11-27 to 2026-12-03 (7 days, 5 logged).\n'
        '2026-11-28: 4120 steps; sleep 7.5 h; resting heart rate 62 bpm.\n'
        'Average steps on days with steps: 3890.';
    test('numbers from the facts pass, with or without separators', () {
      expect(WeeklySummaryPrompt.numbersAreFromFacts('You walked 4,120 steps and slept 7.5 hours.', facts), isTrue);
      expect(WeeklySummaryPrompt.numbersAreFromFacts('Your resting heart rate was 62 bpm.', facts), isTrue);
      expect(WeeklySummaryPrompt.numbersAreFromFacts('You logged 5 of 7 days, with 2 rest days.', facts), isTrue);
    });
    test('an invented figure fails', () {
      expect(WeeklySummaryPrompt.numbersAreFromFacts('You averaged 5000 steps.', facts), isFalse);
      expect(WeeklySummaryPrompt.numbersAreFromFacts('Your heart rate was 70.', facts), isFalse);
    });
  });

  test('a possible crash must be named plainly, in the summary\'s language', () {
    const facts = 'Soreness check: looked like a possible crash on Wednesday.';
    expect(WeeklySummaryPrompt.namesCrash('A possible crash on Wednesday.', facts, 'en'), isTrue);
    expect(WeeklySummaryPrompt.namesCrash('Pareció una posible crisis el miércoles.', facts, 'es'), isTrue);
    expect(WeeklySummaryPrompt.namesCrash('El check mostró un posible cambio en el ritmo.', facts, 'es'), isFalse);
    expect(WeeklySummaryPrompt.namesCrash('痠痛檢查看起來可能發生變化。', facts, 'zh'), isFalse);
    expect(WeeklySummaryPrompt.namesCrash('A calm week.', 'Days logged: 3 of 7.', 'en'), isTrue);
    expect(WeeklySummaryPrompt.instructions('zh'), contains('可能的崩潰'));
    expect(WeeklySummaryPrompt.instructions('zh'), contains('發作日'));
  });

  group('OnDeviceAi bridge', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('zebrapace/ai');
    tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));

    test('anything but iOS is unsupported, without asking the platform', () async {
      final ai = OnDeviceAi(isIOS: false);
      expect(await ai.availability('en'), OnDeviceAiAvailability.unsupported);
      expect(await ai.write(instructions: 'i', prompt: 'p', language: 'en'), isA<OnDeviceAiError>());
    });

    test('maps answers and error codes', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'availability') return 'notEnabled';
        throw PlatformException(code: 'refused');
      });
      final ai = OnDeviceAi(isIOS: true);
      expect(await ai.availability('en'), OnDeviceAiAvailability.notEnabled);
      final r = await ai.write(instructions: 'i', prompt: 'p', language: 'en');
      expect((r as OnDeviceAiError).failure, OnDeviceAiFailure.refused);
      expect(OnDeviceAi.availabilityFrom('deviceNotEligible'), OnDeviceAiAvailability.unsupported);
      expect(OnDeviceAi.failureFrom('whatever'), OnDeviceAiFailure.failed);
    });

    test('passes the text through, trimmed', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => '  A calm week.\n');
      final r = await OnDeviceAi(isIOS: true).write(instructions: 'i', prompt: 'p', language: 'en');
      expect((r as OnDeviceAiText).text, 'A calm week.');
    });
  });
}
