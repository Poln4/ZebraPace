import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Hands the widget snapshot to native code: iOS writes it to the App
/// Group and reloads WidgetKit timelines; Android saves it and updates the
/// app widget. A no-op on web and in tests.
class TodayWidgetBridge {
  static const _channel = MethodChannel('zebrapace/widget');

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  /// The last JSON sent, so unrelated rebuilds don't wake the widget.
  String? _last;

  Future<void> update(String json) async {
    if (!supported || json == _last) return;
    try {
      await _channel.invokeMethod<void>('update', {'json': json});
      _last = json;
    } on MissingPluginException {
      // Older native build without the widget: nothing to update.
    } catch (e) {
      debugPrint('TodayWidgetBridge.update failed: $e');
    }
  }
}
