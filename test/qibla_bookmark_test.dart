import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jabra_islamic_app/models/islamic_models.dart';
import 'package:jabra_islamic_app/services/qibla_service.dart';
import 'package:jabra_islamic_app/services/storage_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
  });

  test('Qibla bearing and distance are finite for Mogadishu', () {
    final bearing = QiblaService.bearingDegrees(2.0469, 45.3182);
    final distance = QiblaService.distanceKm(2.0469, 45.3182);
    expect(bearing, closeTo(345, 1));
    expect(distance, inInclusiveRange(0, 20000));
  });

  test('Ayah bookmarks persist notes and can be removed', () async {
    const bookmark = QuranBookmark(
      surahNumber: 2,
      ayahNumber: 255,
      note: 'Aayadda la jecel yahay',
    );
    await StorageService.instance.saveQuranBookmark(bookmark);
    final saved = StorageService.instance.getQuranBookmarks();
    expect(saved, hasLength(1));
    expect(saved.single.surahNumber, bookmark.surahNumber);
    expect(saved.single.ayahNumber, bookmark.ayahNumber);
    expect(saved.single.note, bookmark.note);

    await StorageService.instance.removeQuranBookmark(bookmark.id);
    expect(StorageService.instance.getQuranBookmarks(), isEmpty);
  });

  test('Quran Ayah favorites persist their text and reject duplicates',
      () async {
    const favorite = QuranAyahFavorite(
      surahNumber: 1,
      ayahNumber: 1,
      surahName: 'Al-Faatiha',
      arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
    );
    await StorageService.instance.saveQuranAyahFavorite(favorite);
    await StorageService.instance.saveQuranAyahFavorite(favorite);

    final saved = StorageService.instance.getQuranAyahFavorites();
    expect(saved, hasLength(1));
    expect(saved.single.surahNumber, favorite.surahNumber);
    expect(saved.single.ayahNumber, favorite.ayahNumber);
    expect(saved.single.arabic, favorite.arabic);
    expect(saved.single.surahName, favorite.surahName);
    expect(StorageService.instance.isQuranAyahFavorite(1, 1), isTrue);

    await StorageService.instance.removeQuranAyahFavorite(favorite.id);
    expect(StorageService.instance.getQuranAyahFavorites(), isEmpty);
  });

  test('Quran reading position persists at Ayah level', () async {
    await StorageService.instance.setLastReadPosition(18, 10);
    expect(StorageService.instance.lastReadSurah, 18);
    expect(StorageService.instance.lastReadAyah, 10);
  });

  test('Hijri date adjustment persists and stays within one day', () async {
    await StorageService.instance.setHijriDateAdjustment(1);
    expect(StorageService.instance.hijriDateAdjustment, 1);
    await StorageService.instance.setHijriDateAdjustment(-1);
    expect(StorageService.instance.hijriDateAdjustment, -1);
    await expectLater(
      () => StorageService.instance.setHijriDateAdjustment(2),
      throwsArgumentError,
    );
  });
}
