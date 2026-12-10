import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jabra_islamic_app/data/islamic_data.dart';
import 'package:jabra_islamic_app/models/islamic_models.dart';
import 'package:jabra_islamic_app/screens/surah_detail_page.dart';
import 'package:jabra_islamic_app/services/storage_service.dart';

void main() {
  const firstArabic = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';
  const secondArabic = 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ';
  const lastArabic = 'وَلَا الضَّالِّينَ';

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
    await StorageService.instance.cacheSurah(1, const [
      AyahItem(numberInSurah: 1, arabic: firstArabic, somali: 'Tijaabo 1'),
      AyahItem(numberInSurah: 2, arabic: secondArabic, somali: 'Tijaabo 2'),
      AyahItem(numberInSurah: 3, arabic: 'Ayah three', somali: 'Tijaabo 3'),
      AyahItem(numberInSurah: 4, arabic: 'Ayah four', somali: 'Tijaabo 4'),
      AyahItem(numberInSurah: 5, arabic: 'Ayah five', somali: 'Tijaabo 5'),
      AyahItem(numberInSurah: 6, arabic: 'Ayah six', somali: 'Tijaabo 6'),
      AyahItem(numberInSurah: 7, arabic: lastArabic, somali: 'Tijaabo 7'),
    ]);
  });

  testWidgets('long press opens actions on first, middle and last Ayahs',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: SurahDetailPage(surah: surahList.first)),
    );
    await tester.pumpAndSettle();

    for (final ayah in [firstArabic, secondArabic, lastArabic]) {
      final matches = find.text(ayah);
      final text = ayah == firstArabic ? matches.last : matches;
      await tester.ensureVisible(text);
      await tester.pumpAndSettle();
      await tester.longPress(text);
      await tester.pumpAndSettle();
      expect(find.text('Dhageyso aayaddan'), findsOneWidget);
      expect(find.text('Wadaag aayadda'), findsOneWidget);
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(find.text('Dhageyso aayaddan'), findsNothing);
    }
  });

  testWidgets('favorites toggle and translation sheet use the selected Ayah',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: SurahDetailPage(surah: surahList.first)),
    );
    await tester.pumpAndSettle();

    final ayah = find.text(secondArabic);
    await tester.longPress(ayah);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ku dar kuwa la jecel yahay'));
    await tester.pumpAndSettle();
    expect(StorageService.instance.isQuranAyahFavorite(1, 2), isTrue);

    await tester.longPress(ayah);
    await tester.pumpAndSettle();
    expect(find.text('Ka saar kuwa la jecel yahay'), findsOneWidget);
    await tester.tap(find.text('Ka saar kuwa la jecel yahay'));
    await tester.pumpAndSettle();
    expect(StorageService.instance.isQuranAyahFavorite(1, 2), isFalse);

    await tester.longPress(ayah);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turjumaad iyo Tafsiir'));
    await tester.pumpAndSettle();
    expect(find.text('Tafsiir lama hayo il la xaqiijiyey.'), findsOneWidget);
    expect(find.text('Tijaabo 2'), findsNWidgets(2));
  });

  testWidgets('scroll gesture dismisses the menu and scrolls the Ayah list',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: SurahDetailPage(surah: surahList.first)),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text(secondArabic));
    await tester.pumpAndSettle();
    expect(find.text('Dhageyso aayaddan'), findsOneWidget);
    final scrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    final before =
        tester.state<ScrollableState>(scrollable.first).position.pixels;
    await tester.dragFrom(const Offset(390, 800), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.text('Dhageyso aayaddan'), findsNothing);
    final after =
        tester.state<ScrollableState>(scrollable.first).position.pixels;
    expect(after, greaterThan(before));
  });
}
