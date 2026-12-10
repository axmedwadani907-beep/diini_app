import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jabra_islamic_app/models/islamic_models.dart';
import 'package:jabra_islamic_app/services/storage_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
  });

  test('prayer tracker stores, reads, and corrects a selected date', () async {
    final date = DateTime(2026, 12, 7);
    await StorageService.instance.setPrayerCompleted(date, 'fajr', true);
    await StorageService.instance.setPrayerCompleted(date, 'isha', true);

    expect(
        StorageService.instance.getPrayerCompletions(date), {'fajr', 'isha'});
    expect(
      StorageService.instance.getPrayerRecordsBetween(date, date).values.single,
      {'fajr', 'isha'},
    );

    await StorageService.instance.setPrayerCompleted(date, 'fajr', false);
    expect(StorageService.instance.getPrayerCompletions(date), {'isha'});
    expect(
        StorageService.instance
            .getPrayerCompletions(date.add(const Duration(days: 1))),
        isEmpty);
  });

  test('prayer tracker discards invalid dates and unknown prayer keys',
      () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'prayer_tracker',
      '{"2026-12-07":["fajr","invalid"],"bad-date":["isha"],'
          '"2026-12-08":["not-a-prayer"]}',
    );

    expect(
      StorageService.instance.getPrayerRecordsBetween(
        DateTime(2026, 12, 7),
        DateTime(2026, 12, 8),
      ),
      {
        '2026-12-07': {'fajr'},
        '2026-12-08': <String>{}
      },
    );
    await expectLater(
      StorageService.instance
          .setPrayerCompleted(DateTime(2026, 12, 7), 'invalid', true),
      throwsArgumentError,
    );
  });

  test('custom dhikr and favorites persist with daily history', () async {
    const item = CustomDhikr(
      id: 'personal-1',
      name: 'My dhikr',
      arabic: '',
      meaning: '',
      target: 12,
    );
    await StorageService.instance.saveCustomDhikr(item);
    await StorageService.instance.setCustomDhikrCount(item.id, 4);
    await StorageService.instance.setCustomDhikrFavorite(item.id, true);

    expect(StorageService.instance.getCustomDhikrs().single.id, item.id);
    expect(StorageService.instance.getCustomDhikrCount(item.id), 4);
    expect(StorageService.instance.isCustomDhikrFavorite(item.id), isTrue);

    await StorageService.instance.incrementTodayDhikr();
    expect(StorageService.instance.getTodayDhikrCount(), 1);
    expect(StorageService.instance.getTotalDhikrCount(), 1);
    expect(StorageService.instance.getDhikrHistory().last.count, 1);
  });

  test('removing a selected custom dhikr clears its selection and state',
      () async {
    const item = CustomDhikr(
      id: 'remove-me',
      name: 'Custom dhikr',
      arabic: '',
      meaning: '',
      target: 10,
    );
    final storage = StorageService.instance;
    await storage.saveCustomDhikr(item);
    await storage.setSelectedDhikrId('custom:${item.id}');
    await storage.setCustomDhikrCount(item.id, 5);
    await storage.setCustomDhikrFavorite(item.id, true);

    await storage.removeCustomDhikr(item.id);

    expect(storage.getCustomDhikrs(), isEmpty);
    expect(storage.selectedDhikrId, isNull);
    expect(storage.getCustomDhikrCount(item.id), 0);
    expect(storage.isCustomDhikrFavorite(item.id), isFalse);
  });
}
