import 'package:health/health.dart';

/// A HealthKit workout not yet reviewed/confirmed into the Activities table.
/// Never saved to the local DB directly — see the plan's "Import with
/// review" flow: the user must tap Add/Edit to confirm before it becomes a
/// real Activity row.
class DetectedWorkout {
  const DetectedWorkout({
    required this.healthkitUuid,
    required this.activityType,
    required this.start,
    required this.end,
    this.activeEnergyKcal,
    this.metsFromMetadata,
    this.heartRateMinBpm,
    this.heartRateMaxBpm,
  });

  final String healthkitUuid;
  final HealthWorkoutActivityType activityType;
  final DateTime start;
  final DateTime end;
  final double? activeEnergyKcal;

  /// Min/max HEART_RATE samples found within [start, end], or null if
  /// HealthKit has no heart rate data for this workout's window.
  final int? heartRateMinBpm;
  final int? heartRateMaxBpm;

  /// Reserved for a future native-bridge source of HKMetadataKeyAverageMETs
  /// — always null today, since the `health` package doesn't surface
  /// workout metadata (confirmed by reading its iOS source; see plan notes).
  final double? metsFromMetadata;

  /// Strength-style workouts (Apple Watch's Traditional / Functional
  /// Strength Training, Core Training; Health Connect's Calisthenics,
  /// Strength Training, Weightlifting) can also be logged as calisthenics.
  bool get isStrength => strengthTypes.contains(activityType);

  static const strengthTypes = {
    HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING,
    HealthWorkoutActivityType.FUNCTIONAL_STRENGTH_TRAINING,
    HealthWorkoutActivityType.STRENGTH_TRAINING,
    HealthWorkoutActivityType.CORE_TRAINING,
    HealthWorkoutActivityType.CALISTHENICS,
    HealthWorkoutActivityType.WEIGHTLIFTING,
  };

  int get durationMin => end.difference(start).inMinutes;

  String get activityLabel =>
      activityType.name.replaceAll('_', ' ').toLowerCase().split(' ').map((w) {
        if (w.isEmpty) return w;
        return w[0].toUpperCase() + w.substring(1);
      }).join(' ');
}
