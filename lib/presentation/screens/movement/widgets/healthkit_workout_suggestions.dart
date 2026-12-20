import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/defaults.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/zebra_theme.dart';
import '../../../../data/healthkit/health_kit_service.dart';
import '../../../../domain/models/activity.dart';
import '../../../../domain/models/detected_workout.dart';
import '../../../../domain/services/mets_estimation_service.dart';
import '../../../../domain/services/mets_summary_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/app_providers.dart';
import '../../../widgets/feeling_picker.dart';
import '../../../widgets/section_card.dart';
import '../../insights/widgets/mets_summary_widget.dart' show effortInlineLabel;
import 'calisthenics_section.dart';

/// "Import with review" flow (plan §4): detected HealthKit workouts show as
/// dismissable suggestion cards the user must tap Add/Edit/Dismiss on —
/// never silently auto-inserted into Activities.
class HealthKitWorkoutSuggestions extends ConsumerStatefulWidget {
  const HealthKitWorkoutSuggestions({super.key});

  @override
  ConsumerState<HealthKitWorkoutSuggestions> createState() => _HealthKitWorkoutSuggestionsState();
}

class _HealthKitWorkoutSuggestionsState extends ConsumerState<HealthKitWorkoutSuggestions> {
  final _dismissed = <String>{};

  @override
  Widget build(BuildContext context) {
    // Apple Health / Health Connect don't exist on web.
    if (kIsWeb) return const SizedBox.shrink();

    final date = ref.watch(selectedDateProvider);
    final workoutsAsync = ref.watch(detectedWorkoutsProvider(date));
    final healthKitEnabledAsync = ref.watch(healthKitEnabledProvider);

    return healthKitEnabledAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, st) => const SizedBox.shrink(),
      data: (enabled) {
        if (!enabled) return const _ConnectAppleHealthCard();

        return workoutsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (e, st) => const SizedBox.shrink(),
          data: (workouts) {
            final visible = workouts.where((w) => !_dismissed.contains(w.healthkitUuid)).toList();
            if (visible.isEmpty) return const SizedBox.shrink();
            return Column(
              children: visible
                  .map((w) => _WorkoutCard(
                        workout: w,
                        onDismiss: () => setState(() => _dismissed.add(w.healthkitUuid)),
                      ))
                  .toList(),
            );
          },
        );
      },
    );
  }
}

class _ConnectAppleHealthCard extends ConsumerWidget {
  const _ConnectAppleHealthCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SectionCard(
      title: usesHealthConnect
          ? l10n.healthConnectWorkoutSuggestionsConnectTitle
          : l10n.healthkitWorkoutSuggestionsConnectTitle,
      caption: l10n.healthkitWorkoutSuggestionsConnectCaption,
      child: SizedBox(
        width: double.infinity,
        child: CupertinoButton(
          color: ZebraColors.brandTeal,
          onPressed: () async {
            await connectHealthKit(ref);
          },
          child: Text(l10n.healthkitWorkoutSuggestionsConnectButton,
              style: TextStyle(color: ZebraColors.onColor)),
        ),
      ),
    );
  }
}

class _WorkoutCard extends ConsumerStatefulWidget {
  const _WorkoutCard({required this.workout, required this.onDismiss});

  final DetectedWorkout workout;
  final VoidCallback onDismiss;

  @override
  ConsumerState<_WorkoutCard> createState() => _WorkoutCardState();
}

/// Apple Health / Health Connect never record carried load or how the
/// session felt, so the card offers the same optional fields as the manual
/// Activities form before Add (collapsed by default to keep the card small).
class _WorkoutCardState extends ConsumerState<_WorkoutCard> {
  late final Future<MetsEstimate> _metsFuture = _estimateMets(ref);
  final _weightController = TextEditingController();
  bool _showDetails = false;
  MentalState? _mental;
  BodyFeeling? _body;

  /// Strength workouts only — remembers the last choice, since someone who
  /// records calisthenics as strength training on the watch does it every time.
  bool _asCalisthenics = false;

  DetectedWorkout get workout => widget.workout;

  @override
  void initState() {
    super.initState();
    if (workout.isStrength) {
      ref
          .read(settingsRepositoryProvider)
          .getString(SettingsKeys.workoutAsCalisthenics, '')
          .then((v) {
        if (mounted && v == '1') setState(() => _asCalisthenics = true);
      });
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SectionCard(
      title: l10n.healthkitWorkoutSuggestionsDetectedTitle(workout.activityLabel),
      child: FutureBuilder<MetsEstimate>(
        future: _metsFuture,
        builder: (context, snapshot) {
          final estimate = snapshot.data;
          // An effort word instead of a raw METs number (see the Insights
          // effort card for the bands).
          final metsText = estimate?.value == null
              ? ''
              : ' · ${effortInlineLabel(l10n, EffortBand.of(estimate!.value!))}';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${workout.durationMin} min'
                '${workout.activeEnergyKcal != null ? ' · ${workout.activeEnergyKcal!.round()} kcal' : ''}'
                '$metsText'
                '${workout.heartRateMinBpm != null ? ' · HR ${workout.heartRateMinBpm}-${workout.heartRateMaxBpm} bpm' : ''}',
                style: const TextStyle(fontSize: 13),
              ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 6),
                minimumSize: Size.zero,
                onPressed: () => setState(() => _showDetails = !_showDetails),
                child: Row(
                  children: [
                    Icon(
                      _showDetails ? CupertinoIcons.chevron_down : CupertinoIcons.chevron_right,
                      size: 14,
                      color: ZebraColors.black,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(l10n.healthkitWorkoutSuggestionsDetailsToggle,
                          style: TextStyle(fontSize: 13, color: ZebraColors.black)),
                    ),
                  ],
                ),
              ),
              if (_showDetails) ...[
                CupertinoTextField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  placeholder: l10n.activitiesSectionWeightPlaceholder,
                ),
                const SizedBox(height: 10),
                FeelingPicker<MentalState>(
                  label: l10n.commonMentalStateLabel,
                  options: MentalState.values,
                  emojiOf: (o) => o.emoji,
                  labelOf: (o) => o.label(l10n),
                  value: _mental,
                  onChanged: (v) => setState(() => _mental = v),
                ),
                const SizedBox(height: 10),
                FeelingPicker<BodyFeeling>(
                  label: l10n.commonBodyFeelingLabel,
                  options: BodyFeeling.values,
                  emojiOf: (o) => o.emoji,
                  labelOf: (o) => o.label(l10n),
                  value: _body,
                  onChanged: (v) => setState(() => _body = v),
                ),
              ],
              if (workout.isStrength) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.workoutAlsoCalisthenicsToggle,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                    CupertinoSwitch(
                      value: _asCalisthenics,
                      onChanged: (v) => setState(() => _asCalisthenics = v),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      color: ZebraColors.brandTeal,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      onPressed: () => _confirm(estimate),
                      child: Text(l10n.healthkitWorkoutSuggestionsAddButton,
                          style: TextStyle(fontSize: 13, color: ZebraColors.onColor)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CupertinoButton(
                      color: ZebraColors.cardBorder,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      onPressed: widget.onDismiss,
                      child: Text(l10n.healthkitWorkoutSuggestionsDismissButton,
                          style: TextStyle(fontSize: 13, color: ZebraColors.black)),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Future<MetsEstimate> _estimateMets(WidgetRef ref) async {
    final date = ref.read(selectedDateProvider);
    final bodyMetrics = await ref.read(bodyMetricsServiceProvider).getCarryForward(date);
    return ref.read(metsEstimationServiceProvider).estimate(
          metsFromMetadata: workout.metsFromMetadata,
          activeEnergyKcal: workout.activeEnergyKcal,
          duration: workout.end.difference(workout.start),
          bodyweightKg: bodyMetrics?.weightKg,
          activityType: workout.activityType,
        );
  }

  Future<void> _confirm(MetsEstimate? estimate) async {
    final date = ref.read(selectedDateProvider);
    await ref.read(activityRepositoryProvider).insert(
          date: date,
          activityName: workout.activityLabel,
          durationMin: workout.durationMin,
          extraWeightKg: double.tryParse(_weightController.text.replaceAll(',', '.')) ?? 0,
          mentalState: _mental,
          bodyFeeling: _body,
          source: ActivitySource.healthkit,
          healthkitUuid: workout.healthkitUuid,
          metsAvg: estimate?.value,
          activeEnergyKcal: workout.activeEnergyKcal,
          heartRateMinBpm: workout.heartRateMinBpm,
          heartRateMaxBpm: workout.heartRateMaxBpm,
        );
    if (workout.isStrength) {
      await ref
          .read(settingsRepositoryProvider)
          .set(SettingsKeys.workoutAsCalisthenics, _asCalisthenics ? '1' : '0');
      // Open the sheet while this card is still mounted — invalidating
      // first would remove the card and its context.
      if (_asCalisthenics && mounted) {
        await showCalisthenicsFromWorkoutSheet(
          context,
          heartRateMinBpm: workout.heartRateMinBpm,
          heartRateMaxBpm: workout.heartRateMaxBpm,
        );
      }
    }
    if (!mounted) return;
    ref.invalidate(detectedWorkoutsProvider(date));
  }
}
