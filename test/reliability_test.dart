import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jabra_islamic_app/data/islamic_data.dart';
import 'package:jabra_islamic_app/services/prayer_service.dart';
import 'package:jabra_islamic_app/services/storage_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
  });

  test('Quran index contains 114 sequential Surahs and 6236 Ayahs', () {
    expect(surahList, hasLength(114));
    expect(surahList.map((surah) => surah.number),
        List<int>.generate(114, (index) => index + 1));
    expect(surahList.fold<int>(0, (sum, surah) => sum + surah.ayahs), 6236);
  });

  test('Hanafi Asr preference changes calculated Asr time', () async {
    final service = PrayerService.instance;
    final date = DateTime(2025, 1, 15);
    final standardAsr =
        service.getEntries(date).firstWhere((entry) => entry.key == 'asr').time;

    await StorageService.instance.setHanafiAsr(true);
    final hanafiAsr =
        service.getEntries(date).firstWhere((entry) => entry.key == 'asr').time;

    expect(hanafiAsr.isAfter(standardAsr), isTrue);
  });
}
