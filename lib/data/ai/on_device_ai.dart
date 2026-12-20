import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Whether Apple's on-device model can write here, and if not, why.
enum OnDeviceAiAvailability {
  available,

  /// iPhone without Apple Intelligence, Android, web, or iOS before 26:
  /// the feature is simply not offered.
  unsupported,

  /// Apple Intelligence is off in iOS Settings.
  notEnabled,

  /// Apple Intelligence is still downloading its model.
  notReady,

  /// The model doesn't support the app's language yet.
  language,
}

enum OnDeviceAiFailure { refused, busy, language, unsupported, failed }

sealed class OnDeviceAiResult {
  const OnDeviceAiResult();
}

class OnDeviceAiText extends OnDeviceAiResult {
  const OnDeviceAiText(this.text);
  final String text;
}

class OnDeviceAiError extends OnDeviceAiResult {
  const OnDeviceAiError(this.failure);
  final OnDeviceAiFailure failure;
}

/// Bridge to the iOS side (AppDelegate.swift, OnDeviceAI). The model runs
/// on the phone: nothing passed here leaves the device.
class OnDeviceAi {
  OnDeviceAi({MethodChannel? channel, bool? isIOS})
    : _channel = channel ?? const MethodChannel('zebrapace/ai'),
      _isIOS = isIOS ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  final MethodChannel _channel;
  final bool _isIOS;

  Future<OnDeviceAiAvailability> availability(String language) async {
    if (!_isIOS) return OnDeviceAiAvailability.unsupported;
    try {
      final answer = await _channel.invokeMethod<String>('availability', {'language': language});
      return availabilityFrom(answer);
    } on PlatformException {
      return OnDeviceAiAvailability.unsupported;
    } on MissingPluginException {
      return OnDeviceAiAvailability.unsupported;
    }
  }

  Future<OnDeviceAiResult> write({
    required String instructions,
    required String prompt,
    required String language,
  }) async {
    if (!_isIOS) return const OnDeviceAiError(OnDeviceAiFailure.unsupported);
    try {
      final text = await _channel.invokeMethod<String>('write', {
        'instructions': instructions,
        'prompt': prompt,
        'language': language,
      });
      final trimmed = text?.trim() ?? '';
      return trimmed.isEmpty ? const OnDeviceAiError(OnDeviceAiFailure.failed) : OnDeviceAiText(trimmed);
    } on PlatformException catch (e) {
      return OnDeviceAiError(failureFrom(e.code));
    } on MissingPluginException {
      return const OnDeviceAiError(OnDeviceAiFailure.unsupported);
    }
  }

  @visibleForTesting
  static OnDeviceAiAvailability availabilityFrom(String? answer) => switch (answer) {
    'available' => OnDeviceAiAvailability.available,
    'notEnabled' => OnDeviceAiAvailability.notEnabled,
    'notReady' => OnDeviceAiAvailability.notReady,
    'language' => OnDeviceAiAvailability.language,
    _ => OnDeviceAiAvailability.unsupported,
  };

  @visibleForTesting
  static OnDeviceAiFailure failureFrom(String code) => switch (code) {
    'refused' => OnDeviceAiFailure.refused,
    'busy' => OnDeviceAiFailure.busy,
    'language' => OnDeviceAiFailure.language,
    'unsupported' => OnDeviceAiFailure.unsupported,
    _ => OnDeviceAiFailure.failed,
  };
}
