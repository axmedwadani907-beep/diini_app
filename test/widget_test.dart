import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jabra_islamic_app/main.dart';
import 'package:jabra_islamic_app/services/storage_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
  });

  testWidgets('JABRA home screen loads without dashboard overflow',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [const Size(320, 640), const Size(800, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(const JabraApp());
      await tester.pumpAndSettle();

      for (var attempt = 0;
          attempt < 8 && find.text('Barashada Islaamka').evaluate().isEmpty;
          attempt++) {
        await tester.drag(
          find.byType(ListView).first,
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();
      }
      final knowledgeTile = find.text('Barashada Islaamka').first;
      expect(knowledgeTile, findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
