import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week5_offline_notes/features/ai/data/ai_usage_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('limits requests per local day and resets on the next day', () async {
    var now = DateTime(2026, 12, 20, 10);
    final usage = AiUsageStore(clock: () => now);

    for (var i = 0; i < AiUsageStore.dailyRequestLimit; i++) {
      expect(await usage.reserveDailyRequest(), isTrue);
    }
    expect(await usage.reserveDailyRequest(), isFalse);

    now = DateTime(2026, 12, 21, 0);
    expect(await usage.reserveDailyRequest(), isTrue);
  });

  test('serves a matching in-memory reply for up to 24 hours', () {
    var now = DateTime(2026, 12, 20, 10);
    final usage = AiUsageStore(clock: () => now);
    usage.cacheReply('  Jadwal kampus? ', 'Periksa kalender akademik.');

    expect(usage.cachedReply('jadwal kampus?'), 'Periksa kalender akademik.');
    expect(usage.cachedReply('jadwal lain'), isNull);

    now = now.add(AiUsageStore.cacheTtl + const Duration(seconds: 1));
    expect(usage.cachedReply('jadwal kampus?'), isNull);
  });
}
