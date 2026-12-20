import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/calisthenics_progressions.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/zebra_theme.dart';
import '../../../../domain/models/calisthenics_set.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/app_providers.dart';
import '../../../widgets/entry_actions.dart';
import '../../../widgets/enum_wrap.dart';
import '../../../widgets/feeling_picker.dart';
import '../../../widgets/section_card.dart';
import 'edit_calisthenics_sheet.dart';
import 'set_values_editor.dart';

class CalisthenicsSection extends ConsumerStatefulWidget {
  const CalisthenicsSection({
    super.key,
    this.initialHeartRateMinBpm,
    this.initialHeartRateMaxBpm,
    this.inSheet = false,
  });

  /// Heart rate range from a watch workout (see
  /// showCalisthenicsFromWorkoutSheet) — prefilled, and restored after each
  /// logged exercise since they all came from the same workout.
  final int? initialHeartRateMinBpm;
  final int? initialHeartRateMaxBpm;

  /// Shown open (not collapsible) inside the from-workout sheet.
  final bool inSheet;

  @override
  ConsumerState<CalisthenicsSection> createState() => _CalisthenicsSectionState();
}

class _CalisthenicsSectionState extends ConsumerState<CalisthenicsSection> {
  CalisthenicsExercise _exercise = CalisthenicsExercise.pushups;
  String? _progression;
  ContractionMode? _contractionMode;
  SetUnit _unit = SetUnit.reps;
  List<int> _setValues = const [];
  late final _hrMinController =
      TextEditingController(text: widget.initialHeartRateMinBpm?.toString() ?? '');
  late final _hrMaxController =
      TextEditingController(text: widget.initialHeartRateMaxBpm?.toString() ?? '');
  double _comfort = 3.0;
  MentalState? _mental;
  BodyFeeling? _body;
  String? _celebration;
  String? _goalCelebration;

  bool _logIssue = false;
  InjuryZone _issueZone = InjuryZone.wrist;
  InjuryKind _issueKind = InjuryKind.joint;
  InjuryType _issueType = InjuryType.subluxation;
  final _issueNoteController = TextEditingController();
  bool _issueLogged = false;

  @override
  void dispose() {
    _hrMinController.dispose();
    _hrMaxController.dispose();
    _issueNoteController.dispose();
    super.dispose();
  }

  CalisthenicsLevel _levelFor(AppLocalizations l10n) {
    final levels = _exercise.levels(l10n);
    return levels.firstWhere((lvl) => lvl.name == _progression, orElse: () => levels.first);
  }

  /// Holds default to seconds and, if nothing's picked yet, to the
  /// isometric contraction mode.
  void _setUnit(SetUnit unit) {
    _unit = unit;
    if (unit == SetUnit.seconds) _contractionMode ??= ContractionMode.isometric;
  }

  String _goalLabel(AppLocalizations l10n, CalisthenicsLevel level) {
    if (level.unit == SetUnit.seconds) {
      return level.bothSides
          ? l10n.calisthenicsSectionGoalHoldBothSides(level.targetSets, level.targetValue)
          : l10n.calisthenicsSectionGoalHold(level.targetSets, level.targetValue);
    }
    return level.bothSides
        ? l10n.calisthenicsSectionGoalRepsBothSides(level.targetSets, level.targetValue)
        : l10n.calisthenicsSectionGoalReps(level.targetSets, level.targetValue);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final levels = _exercise.levels(l10n);
    _progression ??= levels.first.name;
    final currentLevel = _levelFor(l10n);
    final date = ref.watch(selectedDateProvider);
    final loggedSetsAsync = ref.watch(_calisthenicsForDateProvider(date));

    // A goal in reps says nothing about seconds held (or vice versa), so
    // goal tracking pauses when the logged unit differs from the level's.
    final unitMatches = _unit == currentLevel.unit;
    final metGoal = unitMatches &&
        meetsGoal(_setValues,
            targetSets: currentLevel.targetSets, targetValue: currentLevel.targetValue);
    final valueProgress = unitMatches
        ? goalProgress(_setValues,
            targetSets: currentLevel.targetSets, targetValue: currentLevel.targetValue)
        : 0.0;

    return SectionCard(
      title: l10n.calisthenicsSectionTitle,
      collapsible: !widget.inSheet,
      // Collapsed by default (Movement leads with Steps + Activities);
      // the summary says whether anything's inside.
      initiallyExpanded: widget.inSheet,
      collapsedSummary: _countSummary(l10n, loggedSetsAsync.valueOrNull?.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.calisthenicsSectionExerciseLabel,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          // Chips rather than a segmented control — seven exercises don't
          // fit one row at phone width.
          EnumWrap<CalisthenicsExercise>(
            options: CalisthenicsExercise.values,
            labelOf: (e) => e.label(l10n),
            value: _exercise,
            onChanged: (v) => setState(() {
              _exercise = v;
              final first = v.levels(l10n).first;
              _progression = first.name;
              _setUnit(first.unit);
            }),
          ),
          const SizedBox(height: 10),
          Text(l10n.calisthenicsSectionProgressionTierLabel,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          EnumWrap<String>(
            options: [for (final lvl in levels) lvl.name],
            labelOf: (name) => name,
            value: _progression!,
            onChanged: (v) => setState(() {
              _progression = v;
              _setUnit(levels.firstWhere((lvl) => lvl.name == v).unit);
            }),
          ),
          const SizedBox(height: 10),
          SetValuesEditor(
            initialValues: const [null, null, null],
            unit: _unit,
            onUnitChanged: (u) => setState(() => _setUnit(u)),
            onChanged: (values) => setState(() => _setValues = values),
          ),
          const SizedBox(height: 10),
          Text(l10n.commonHeartRateLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: CupertinoTextField(
                  controller: _hrMinController,
                  keyboardType: TextInputType.number,
                  placeholder: l10n.commonHeartRateMinPlaceholder,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CupertinoTextField(
                  controller: _hrMaxController,
                  keyboardType: TextInputType.number,
                  placeholder: l10n.commonHeartRateMaxPlaceholder,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(_goalLabel(l10n, currentLevel),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
              ),
              if (metGoal)
                Text(l10n.calisthenicsSectionGoalMetBadge,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
          if (!unitMatches) ...[
            const SizedBox(height: 4),
            Text(l10n.calisthenicsSectionGoalUnitMismatch,
                style: const TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic)),
          ],
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Stack(
                children: [
                  Container(color: ZebraColors.bg),
                  FractionallySizedBox(
                    widthFactor: valueProgress,
                    child: Container(
                        color: metGoal ? ZebraColors.brandTeal : ZebraColors.teal),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(l10n.calisthenicsSectionContractionModeLabel,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: ContractionMode.values.map((m) {
              final selected = m == _contractionMode;
              return GestureDetector(
                onTap: () => setState(() => _contractionMode = m),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected ? ZebraColors.brandTeal : ZebraColors.bg,
                    border: Border.all(color: ZebraColors.edge),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(m.label(l10n),
                      style: TextStyle(fontSize: 11, color: ZebraColors.textOn(selected ? ZebraColors.brandTeal : ZebraColors.bg))),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Text(
              l10n.calisthenicsSectionComfortLabel(
                  _comfort.toStringAsFixed(1), comfortLabel(l10n, _comfort)),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          CupertinoSlider(
            value: _comfort,
            min: 1,
            max: 5,
            divisions: 40,
            onChanged: (v) => setState(() => _comfort = v),
          ),
          const SizedBox(height: 8),
          FeelingPicker<MentalState>(
            label: l10n.calisthenicsSectionMentalStateLabel,
            options: MentalState.values,
            emojiOf: (o) => o.emoji,
            labelOf: (o) => o.label(l10n),
            value: _mental,
            onChanged: (v) => setState(() => _mental = v),
          ),
          const SizedBox(height: 10),
          FeelingPicker<BodyFeeling>(
            label: l10n.calisthenicsSectionBodyFeelingLabel,
            options: BodyFeeling.values,
            emojiOf: (o) => o.emoji,
            labelOf: (o) => o.label(l10n),
            value: _body,
            onChanged: (v) => setState(() => _body = v),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(l10n.calisthenicsSectionLogIssueToggle,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              CupertinoSwitch(
                value: _logIssue,
                onChanged: (v) => setState(() => _logIssue = v),
              ),
            ],
          ),
          if (_logIssue) ...[
            const SizedBox(height: 8),
            Text(l10n.injuriesSectionZoneLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            EnumWrap<InjuryZone>(
              options: InjuryZone.values,
              labelOf: (z) => z.label(l10n),
              value: _issueZone,
              onChanged: (v) => setState(() => _issueZone = v),
            ),
            const SizedBox(height: 10),
            Text(l10n.injuriesSectionKindLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            EnumWrap<InjuryKind>(
              options: InjuryKind.values,
              labelOf: (k) => k.label(l10n),
              value: _issueKind,
              onChanged: (v) => setState(() => _issueKind = v),
            ),
            const SizedBox(height: 10),
            Text(l10n.injuriesSectionTypeLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            EnumWrap<InjuryType>(
              options: InjuryType.values,
              labelOf: (t) => t.label(l10n),
              value: _issueType,
              onChanged: (v) => setState(() => _issueType = v),
            ),
            const SizedBox(height: 10),
            CupertinoTextField(
              controller: _issueNoteController,
              placeholder: l10n.injuriesSectionNotePlaceholder,
              maxLines: 2,
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: ZebraColors.brandTeal,
              onPressed: _setValues.isEmpty ? null : _save,
              child: Text(l10n.calisthenicsSectionLogButton,
                  style: TextStyle(color: ZebraColors.onColor)),
            ),
          ),
          if (_celebration != null) ...[
            const SizedBox(height: 8),
            Text(_celebration!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
          if (_goalCelebration != null) ...[
            const SizedBox(height: 8),
            Text(_goalCelebration!,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
          if (_issueLogged) ...[
            const SizedBox(height: 8),
            Text(l10n.calisthenicsSectionIssueLoggedConfirmation,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 10),
          loggedSetsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (e, st) => Text('$e'),
            data: (sets) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: sets
                  .map((s) => GestureDetector(
                        onTap: () => _handleItemTap(s),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                              l10n.calisthenicsSectionListItem(s.exercise.label(l10n),
                                      s.progression, formatSetValues(l10n, s.setValues, s.unit)) +
                                  (s.heartRateMinBpm != null
                                      ? ' · ${l10n.commonHeartRateRangeLabel(s.heartRateMinBpm!, s.heartRateMaxBpm!)}'
                                      : ''),
                              style: const TextStyle(
                                  fontSize: 12.5, decoration: TextDecoration.underline)),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final date = ref.read(selectedDateProvider);
    final settings = ref.read(settingsSnapshotProvider).valueOrNull;
    final level = _levelFor(l10n);
    await ref.read(calisthenicsRepositoryProvider).insert(
          date: date,
          exercise: _exercise,
          progression: _progression!,
          setValues: _setValues,
          unit: _unit,
          comfortScore: _comfort,
          mentalState: _mental,
          bodyFeeling: _body,
          contractionMode: _contractionMode,
          heartRateMinBpm: int.tryParse(_hrMinController.text),
          heartRateMaxBpm: int.tryParse(_hrMaxController.text),
        );

    final loggedIssue = _logIssue;
    if (loggedIssue) {
      final exerciseLabel = _exercise.label(l10n);
      final note = _issueNoteController.text.trim();
      await ref.read(injuryRepositoryProvider).insert(
            dateStarted: date,
            zone: _issueZone,
            kind: _issueKind,
            type: _issueType,
            note: note.isEmpty ? exerciseLabel : '$exerciseLabel — $note',
          );
      _issueNoteController.clear();
    }

    final comfortMilestone = await ref.read(calisthenicsServiceProvider).checkComfortMilestone(
          _exercise.db,
          date,
          comfortThreshold: settings?.comfortThreshold ?? 3.8,
        );
    final goalMilestone = await ref.read(calisthenicsServiceProvider).checkGoalMilestone(
          _exercise.db,
          date,
          targetSets: level.targetSets,
          targetValue: level.targetValue,
          unit: level.unit,
        );
    setState(() {
      _celebration = comfortMilestone
          ? l10n.calisthenicsSectionMilestoneCelebration(_exercise.label(l10n))
          : null;
      _goalCelebration = goalMilestone
          ? l10n.calisthenicsSectionGoalMilestoneCelebration(_exercise.label(l10n))
          : null;
      _issueLogged = loggedIssue;
      _logIssue = false;
      _hrMinController.text = widget.initialHeartRateMinBpm?.toString() ?? '';
      _hrMaxController.text = widget.initialHeartRateMaxBpm?.toString() ?? '';
    });
  }

  Future<void> _handleItemTap(CalisthenicsSet set) async {
    final l10n = AppLocalizations.of(context);
    final action = await showEntryActionSheet(context, l10n);
    if (!mounted) return;
    if (action == EntryAction.edit) {
      await showEditCalisthenicsSheet(context, set);
    } else if (action == EntryAction.delete) {
      final confirmed = await confirmDelete(context, l10n);
      if (confirmed) {
        await ref.read(calisthenicsRepositoryProvider).delete(set.id);
      }
    }
  }
}

/// Opened after adding a strength workout from Apple Health / Health
/// Connect with "Also log as calisthenics" on: the usual calisthenics form,
/// with the workout's heart rate filled in. Several exercises can be logged
/// before Done.
Future<void> showCalisthenicsFromWorkoutSheet(
  BuildContext context, {
  int? heartRateMinBpm,
  int? heartRateMaxBpm,
}) {
  return showCupertinoModalPopup(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return SafeArea(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: BoxDecoration(
            color: ZebraColors.paper,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(l10n.workoutCalisthenicsSheetTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.workoutCalisthenicsSheetDone),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(l10n.workoutCalisthenicsSheetCaption,
                    style: const TextStyle(fontSize: 13)),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: CalisthenicsSection(
                    initialHeartRateMinBpm: heartRateMinBpm,
                    initialHeartRateMaxBpm: heartRateMaxBpm,
                    inSheet: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

final _calisthenicsForDateProvider = StreamProvider.family((ref, String date) {
  return ref.watch(calisthenicsRepositoryProvider).watchForDate(date);
});

String? _countSummary(AppLocalizations l10n, int? count) =>
    count == null || count == 0 ? null : l10n.sectionCollapsedLoggedCount(count);
