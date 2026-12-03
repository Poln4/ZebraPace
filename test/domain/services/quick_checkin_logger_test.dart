import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebrapace_app/core/constants/enums.dart';
import 'package:zebrapace_app/data/db/app_database.dart';
import 'package:zebrapace_app/data/repositories/checkin_repository.dart';
import 'package:zebrapace_app/data/repositories/daily_log_repository.dart';
import 'package:zebrapace_app/domain/services/quick_checkin_logger.dart';

void main() {
  late AppDatabase db;
  late CheckinRepository checkins;
  late DailyLogRepository logs;
  late QuickCheckinLogger logger;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    checkins = CheckinRepository(db);
    logs = DailyLogRepository(db);
    logger = QuickCheckinLogger(checkins, logs);
  });
  tearDown(() => db.close());

  final now = DateTime(2026, 12, 4, 15, 30);

  test('logs a body-only check-in: mental state left unrecorded, not guessed', () async {
    await logger.logBody(BodyFeeling.achy, now: now);
    final saved = await checkins.watchForDate('2026-12-04').first;
    expect(saved, hasLength(1));
    expect(saved.single.bodyFeeling, BodyFeeling.achy);
    expect(saved.single.mentalState, isNull);
  });

  test("keeps the day's mental summary from an earlier full check-in; body moves", () async {
    final log = await logs.getOrCreateDailyLog('2026-12-04');
    await logs.upsertDailyLog(log.copyWith(mentalState: MentalState.good, bodyFeeling: BodyFeeling.good));
    await logger.logBody(BodyFeeling.achy, now: now);
    final after = await logs.getOrCreateDailyLog('2026-12-04');
    expect(after.mentalState, MentalState.good);
    expect(after.bodyFeeling, BodyFeeling.achy);
  });

  test('a full check-in still stores both', () async {
    await checkins.insert(date: '2026-12-04', mentalState: MentalState.low, bodyFeeling: BodyFeeling.manageable);
    final saved = await checkins.watchForDate('2026-12-04').first;
    expect(saved.single.mentalState, MentalState.low);
  });

  test('action ids round-trip; anything else is ignored', () {
    for (final b in QuickCheckinLogger.offered) {
      expect(QuickCheckinLogger.fromActionId(QuickCheckinLogger.actionId(b)), b);
    }
    expect(QuickCheckinLogger.offered, [BodyFeeling.achy, BodyFeeling.manageable, BodyFeeling.good]);
    expect(QuickCheckinLogger.fromActionId(null), isNull);
    expect(QuickCheckinLogger.fromActionId('tab:0'), isNull);
    expect(QuickCheckinLogger.fromActionId('body:flying'), isNull);
  });
}
