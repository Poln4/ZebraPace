import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/zebra_theme.dart';
import '../../../../data/ai/on_device_ai.dart';
import '../../../../domain/services/weekly_summary_facts.dart';
import '../../../../domain/services/weekly_summary_prompt.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/ai_providers.dart';
import '../../../../providers/app_providers.dart';
import '../../../widgets/section_card.dart';

/// "Your week in words": a short AI summary of the last 7 days, written on
/// the iPhone by Apple's on-device model from the facts this card shows
/// under "What does the AI read?". Free, no account, nothing sent.
/// Hidden where the model can't run (Android, web, older iPhones).
/// Display only: nothing reads the text back, so it can never change a
/// goal, the caution line or a warning (business_plan.md § 3).
class WeeklySummaryCard extends ConsumerStatefulWidget {
  const WeeklySummaryCard({super.key});

  @override
  ConsumerState<WeeklySummaryCard> createState() => _WeeklySummaryCardState();
}

class _WeeklySummaryCardState extends ConsumerState<WeeklySummaryCard> {
  bool _busy = false;
  bool _showFacts = false;
  String? _facts;

  /// The last summary written; stays on screen if a retry fails.
  String? _text;

  /// The latest failure, for the status line; null after a success.
  OnDeviceAiFailure? _failure;
  bool _copied = false;

  String get _language {
    final code = Localizations.localeOf(context).languageCode;
    return const {'es', 'en', 'zh'}.contains(code) ? code : 'en';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final availability = ref.watch(onDeviceAiAvailabilityProvider(_language)).valueOrNull;
    final unavailable = switch (availability) {
      OnDeviceAiAvailability.notEnabled => l10n.weeklyUnavailableNotEnabled,
      OnDeviceAiAvailability.notReady => l10n.weeklyUnavailableNotReady,
      OnDeviceAiAvailability.language => l10n.weeklyUnavailableLanguage,
      _ => null,
    };
    // Not offered at all where the model can't run; nothing while checking.
    if (availability == null || availability == OnDeviceAiAvailability.unsupported) {
      return const SizedBox.shrink();
    }
    final text = _text;

    return SectionCard(
      title: l10n.weeklyTitle,
      caption: l10n.weeklyCaption,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (unavailable != null)
            Text(unavailable, style: TextStyle(fontSize: 13, color: ZebraColors.secondaryText))
          else ...[
            if (text != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ZebraColors.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ZebraColors.edge),
                ),
                child: Text(text, style: const TextStyle(fontSize: 14.5, height: 1.4)),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.weeklyAiNote, style: TextStyle(fontSize: 11.5, color: ZebraColors.secondaryText)),
                  ),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(32, 32),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: text));
                      if (mounted) setState(() => _copied = true);
                    },
                    child: Text(_copied ? l10n.weeklyCopied : l10n.weeklyCopy, style: const TextStyle(fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: ZebraColors.brandTeal,
                onPressed: _busy ? null : _write,
                child: _busy
                    ? const CupertinoActivityIndicator()
                    : Text(
                        text == null ? l10n.weeklyButton : l10n.weeklyAgain,
                        style: TextStyle(color: ZebraColors.onColor),
                      ),
              ),
            ),
            if (_status(l10n) case final status?) ...[
              const SizedBox(height: 6),
              Text(status, style: TextStyle(fontSize: 12.5, color: ZebraColors.secondaryText)),
            ],
            CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: const Size(32, 32),
              onPressed: _toggleFacts,
              child: Text(l10n.weeklyWhatsSent, style: const TextStyle(fontSize: 13)),
            ),
            if (_showFacts && _facts != null) ...[
              Text(l10n.weeklyWhatsSentNote, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              Text(_facts!, style: const TextStyle(fontSize: 11.5, fontFamily: 'Menlo', height: 1.35)),
            ],
          ],
        ],
      ),
    );
  }

  /// One line under the button when something went wrong.
  String? _status(AppLocalizations l10n) => switch (_failure) {
    null => null,
    OnDeviceAiFailure.busy => l10n.weeklyErrorBusy,
    OnDeviceAiFailure.refused => l10n.weeklyErrorRefused,
    OnDeviceAiFailure.language => l10n.weeklyUnavailableLanguage,
    OnDeviceAiFailure.unsupported || OnDeviceAiFailure.failed => l10n.weeklyErrorFailed,
  };

  Future<String> _buildFacts() async {
    final l10n = AppLocalizations.of(context);
    final end = ref.read(selectedDateProvider);
    final w = WeeklySummaryFacts.window(end);
    final logs = await ref.read(dailyLogRepositoryProvider).getRange(w.start, w.end);
    final checks = await ref.read(sorenessCheckRepositoryProvider).getRange(w.start, w.end);
    final activities = await ref.read(activityRepositoryProvider).getRange(w.start, w.end);
    final calisthenics = await ref.read(calisthenicsRepositoryProvider).getRange(w.start, w.end);
    final therapies = await ref.read(therapyRepositoryProvider).getRange(w.start, w.end);
    return WeeklySummaryFacts.digest(
      endKey: end,
      logs: logs,
      sorenessChecks: checks,
      activities: activities,
      calisthenics: calisthenics,
      therapies: therapies,
      exerciseLabel: (c) => c.exercise.label(l10n),
    );
  }

  Future<void> _toggleFacts() async {
    if (!_showFacts) {
      final facts = await _buildFacts();
      if (!mounted) return;
      setState(() => _facts = facts);
    }
    setState(() => _showFacts = !_showFacts);
  }

  /// Writes on the phone. A small model can slip: state a number the log
  /// doesn't have, or soften a possible crash into something vaguer. Such a
  /// draft is thrown away and written once more, and never shown if it
  /// slips again.
  Future<void> _write() async {
    final language = _language;
    setState(() {
      _busy = true;
      _copied = false;
    });
    final facts = await _buildFacts();
    final ai = ref.read(onDeviceAiProvider);
    OnDeviceAiResult result = const OnDeviceAiError(OnDeviceAiFailure.failed);
    for (var attempt = 0; attempt < 2; attempt++) {
      result = await ai.write(
        instructions: WeeklySummaryPrompt.instructions(language),
        prompt: WeeklySummaryPrompt.prompt(facts),
        language: language,
      );
      if (result is! OnDeviceAiText) break;
      if (WeeklySummaryPrompt.numbersAreFromFacts(result.text, facts) &&
          WeeklySummaryPrompt.namesCrash(result.text, facts, language)) {
        break;
      }
      result = const OnDeviceAiError(OnDeviceAiFailure.refused);
    }
    if (!mounted) return;
    setState(() {
      _facts = facts;
      _busy = false;
      switch (result) {
        case OnDeviceAiText(:final text):
          _text = text;
          _failure = null;
        case OnDeviceAiError(:final failure):
          _failure = failure;
      }
    });
  }
}
