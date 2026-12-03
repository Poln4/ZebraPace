import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:zebrapace_app/core/constants/enums.dart';
import 'package:zebrapace_app/data/db/app_database.dart';
import 'package:zebrapace_app/data/healthkit/health_kit_service.dart';
import 'package:zebrapace_app/data/repositories/daily_log_repository.dart';
import 'package:zebrapace_app/data/repositories/liquid_log_repository.dart';
import 'package:zebrapace_app/domain/services/hydration_service.dart';

HealthDataPoint _water(String source, double liters) => HealthDataPoint(
      uuid: '$source$liters',
      value: NumericHealthValue(numericValue: liters),
      type: HealthDataType.WATER,
      unit: HealthDataUnit.LITER,
      dateFrom: DateTime(2026, 12, 4, 9),
      dateTo: DateTime(2026, 12, 4, 9),
      sourcePlatform: HealthPlatformType.appleHealth,
      sourceDeviceId: 'd',
      sourceId: source,
      sourceName: source,
    );

void main() {
  test("other apps' water is summed; ZebraPace's own sample is left out", () {
    expect(
      otherAppsWaterMl([
        _water('com.waterminder', 0.25),
        _water(ownHealthSourceId, 1.8),
        _water('com.apple.Health', 0.5),
      ]),
      750,
    );
    expect(otherAppsWaterMl([]), 0);
  });

  group('HydrationService → Health', () {
    late AppDatabase db;
    late List<(String, double)> sent;
    late HydrationService service;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      sent = [];
      service = HydrationService(
        LiquidLogRepository(db),
        DailyLogRepository(db),
        onDayTotal: (date, credit) async => sent.add((date, credit)),
      );
    });
    tearDown(() => db.close());

    test('every change sends the day\'s new water-equivalent total', () async {
      await service.logDrink(date: '2026-12-04', drinkType: DrinkType.water, amountMlRaw: 300);
      await service.logDrink(date: '2026-12-04', drinkType: DrinkType.coffee, amountMlRaw: 200);
      expect(sent.last.$1, '2026-12-04');
      expect(sent.last.$2, closeTo(300 + 200 * 0.9, 0.001));
      await service.resetToday('2026-12-04');
      expect(sent.last.$2, 0); // Health's sample for the day is removed
    });

    test('a Health failure never blocks logging', () async {
      final failing = HydrationService(
        LiquidLogRepository(db),
        DailyLogRepository(db),
        onDayTotal: (_, _) async => throw Exception('Health unavailable'),
      );
      await failing.logDrink(date: '2026-12-04', drinkType: DrinkType.water, amountMlRaw: 250);
      final log = await DailyLogRepository(db).getOrCreateDailyLog('2026-12-04');
      expect(log.waterMlRaw, 250);
    });
  });
}
