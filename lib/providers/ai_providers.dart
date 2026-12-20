import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ai/on_device_ai.dart';

/// Apple's on-device model, for the weekly summary (free, nothing sent).
final onDeviceAiProvider = Provider<OnDeviceAi>((ref) => OnDeviceAi());

/// Checked each time Insights is opened, so turning Apple Intelligence on
/// (or its model finishing its download) shows up without a restart.
final onDeviceAiAvailabilityProvider = FutureProvider.autoDispose.family<OnDeviceAiAvailability, String>(
  (ref, language) => ref.watch(onDeviceAiProvider).availability(language),
);
