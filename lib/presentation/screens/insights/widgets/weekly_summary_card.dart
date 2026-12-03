import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/zebra_theme.dart';
import '../../../../core/utils/intl_locale.dart';
import '../../../../data/plus/ai_generate_service.dart';
import '../../../../domain/services/weekly_summary_facts.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/cloud_sync_providers.dart';
import '../../../../providers/plus_providers.dart';
import '../../../widgets/section_card.dart';

/// "Your week in words": a short AI summary of the last 7 days, written in
/// the cloud from the facts this card shows under "What gets sent?". One
/// free each week per account, then 1 credit (ai-generate, migration 013).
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

  /// The latest outcome, for the status line.
  AiResult? _result;
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signedIn = ref.watch(cloudUserProvider) != null;
    final text = _text;

    return SectionCard(
      title: l10n.weeklyTitle,
      caption: l10n.weeklyCaption,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!signedIn)
            Text(l10n.weeklyNeedsAccount,
                style: TextStyle(fontSize: 13, color: ZebraColors.secondaryText))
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
                    child: Text(l10n.weeklyAiNote,
                        style: TextStyle(fontSize: 11.5, color: ZebraColors.secondaryText)),
                  ),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(32, 32),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: text));
                      if (mounted) setState(() => _copied = true);
                    },
                    child: Text(_copied ? l10n.weeklyCopied : l10n.weeklyCopy,
                        style: const TextStyle(fontSize: 13)),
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
                    : Text(text == null ? l10n.weeklyButton : l10n.weeklyAgain,
                        style: TextStyle(color: ZebraColors.onColor)),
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
              Text(_facts!,
                  style: const TextStyle(fontSize: 11.5, fontFamily: 'Menlo', height: 1.35)),
            ],
          ],
        ],
      ),
    );
  }

  /// One line under the button: what paid for it, when the next free one
  /// opens, or what went wrong (nothing is spent on any failure).
  String? _status(AppLocalizations l10n) {
    String date(DateTime d) => DateFormat.MMMEd(intlLocaleOf(context)).format(d.toLocal());
    return switch (_result) {
      null => null,
      AiText(free: true, :final nextFreeAt) =>
        nextFreeAt == null ? null : l10n.weeklyFree(date(nextFreeAt)),
      AiText(:final balance) => l10n.weeklyPaid(balance ?? 0),
      AiNoCredits(:final nextFreeAt) =>
        l10n.weeklyNoCredits(nextFreeAt == null ? '' : date(nextFreeAt)),
      AiError(:final failure) => switch (failure) {
          AiFailure.signedOut => l10n.weeklyNeedsAccount,
          AiFailure.offline => l10n.weeklyErrorOffline,
          AiFailure.busy => l10n.weeklyErrorBusy,
          AiFailure.refused => l10n.weeklyErrorRefused,
          AiFailure.failed => l10n.weeklyErrorFailed,
        },
    };
  }

  Future<String> _buildFacts() async {
    final l10n = AppLocalizations.of(context);
    final end = ref.read(selectedDateProvider);
    final w = WeeklySummaryFacts.window(end);
    final logs = await ref.read(dailyLogRepositoryProvider).getRange(w.start, w.end);
    final checks = await ref.read(sorenessCheckRepositoryProvider).getRange(w.start, w.end);
    final activities = await ref.read(activityRepositoryProvider).getRange(w.start, w.end);
    final calisthenics = await ref.read(calisthenicsRepositoryProvider).getRange(w.start, w.end);
    final therapies = await ref.read(therapyRepositoryProvider).getRange(w.start, w.end);
    return WeeklySummaryFacts.build(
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

  Future<void> _write() async {
    final language = Localizations.localeOf(context).languageCode;
    setState(() {
      _busy = true;
      _copied = false;
    });
    final facts = await _buildFacts();
    final result = await ref.read(aiGenerateServiceProvider).generate(
          task: AiGenerateService.weeklyTask,
          language: const {'es', 'en', 'zh'}.contains(language) ? language : 'en',
          facts: facts,
        );
    if (!mounted) return;
    setState(() {
      _facts = facts;
      _busy = false;
      _result = result;
      if (result is AiText) _text = result.text;
    });
    if (result is AiText && !result.free) ref.invalidate(aiCreditBalanceProvider);
  }
}
