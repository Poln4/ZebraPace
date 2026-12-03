import '../../core/constants/enums.dart';
import '../../core/utils/date_utils.dart';
import '../../data/repositories/checkin_repository.dart';
import '../../data/repositories/daily_log_repository.dart';

/// A body-only check-in, as logged from the check-in reminder's buttons
/// (one tap, app not opened). Mental state is left unrecorded rather than
/// guessed, and the day's mental summary from an earlier check-in is kept;
/// only the body summary moves to the new value, as a full check-in would.
/// Used by the app and by the notification's background handler.
class QuickCheckinLogger {
  QuickCheckinLogger(this._checkins, this._dailyLogs);

  final CheckinRepository _checkins;
  final DailyLogRepository _dailyLogs;

  /// Notification action ids: `body:` + the BodyFeeling name.
  static const actionPrefix = 'body:';

  /// The body feelings offered on the reminder, in button order.
  static const offered = [BodyFeeling.achy, BodyFeeling.manageable, BodyFeeling.good];

  static String actionId(BodyFeeling b) => '$actionPrefix${b.name}';

  static BodyFeeling? fromActionId(String? id) {
    if (id == null || !id.startsWith(actionPrefix)) return null;
    final name = id.substring(actionPrefix.length);
    return BodyFeeling.values.where((b) => b.name == name).firstOrNull;
  }

  Future<void> logBody(BodyFeeling body, {DateTime? now}) async {
    final date = dateKey(now ?? DateTime.now());
    await _checkins.insert(date: date, mentalState: null, bodyFeeling: body);
    final log = await _dailyLogs.getOrCreateDailyLog(date);
    await _dailyLogs.upsertDailyLog(log.copyWith(bodyFeeling: body));
  }
}
