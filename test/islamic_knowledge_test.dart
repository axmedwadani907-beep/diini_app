import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jabra_islamic_app/data/islamic_data.dart';
import 'package:jabra_islamic_app/data/islamic_knowledge_data.dart';
import 'package:jabra_islamic_app/services/storage_service.dart';
import 'package:jabra_islamic_app/screens/islamic_knowledge_page.dart';
import 'package:jabra_islamic_app/widgets/common_widgets.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
  });

  test('knowledge reading references point to valid Quran ayahs', () {
    for (final reading in [...prophetReadings, ...lessonReadings]) {
      expect(reading.surah, inInclusiveRange(1, surahList.length));
      expect(
        reading.ayah,
        inInclusiveRange(1, surahList[reading.surah - 1].ayahs),
      );
    }
    expect(namesInAlHashr, isNotEmpty);
    expect(namesInAlHashr.map((name) => name.transliteration).toSet().length,
        namesInAlHashr.length);
    expect(namesInAlHashr.every((name) => name.ayah >= 22 && name.ayah <= 24),
        isTrue);
  });

  test('quiz answers are valid and attempts persist in history', () async {
    for (final questions in knowledgeQuiz.values) {
      for (final question in questions) {
        expect(question.choices, isNotEmpty);
        expect(question.answerIndex,
            inInclusiveRange(0, question.choices.length - 1));
        expect(question.explanation, isNotEmpty);
      }
      expect(
        scoreKnowledgeQuiz(questions, {
          for (var index = 0; index < questions.length; index++)
            index: questions[index].answerIndex,
        }),
        questions.length,
      );
      expect(scoreKnowledgeQuiz(questions, {}), 0);
    }

    await StorageService.instance.saveIslamicQuizAttempt(
      level: 'Bilow',
      score: 2,
      total: 3,
      date: DateTime(2026, 12, 10),
    );

    expect(StorageService.instance.getIslamicQuizHistory(), [
      {
        'level': 'Bilow',
        'score': 2,
        'total': 3,
        'date': '2026-12-10T00:00:00.000',
      },
    ]);
    await expectLater(
      StorageService.instance.saveIslamicQuizAttempt(
        level: 'Bilow',
        score: 4,
        total: 3,
      ),
      throwsArgumentError,
    );
  });

  test('knowledge name favorites persist', () async {
    await StorageService.instance
        .setFavoriteKnowledgeNames({'Ar-Rahman', 'Al-Malik'});
    expect(StorageService.instance.getFavoriteKnowledgeNames(),
        {'Ar-Rahman', 'Al-Malik'});
  });

  testWidgets('knowledge page exposes its learning sections', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: IslamicKnowledgePage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Barashada Islaamka'), findsOneWidget);

    final tabController = DefaultTabController.of(
      tester.element(find.byType(TabBar).first),
    );
    tabController.animateTo(1);
    await tester.pumpAndSettle();
    expect(find.text('Qisooyinka Qur’aanka'), findsOneWidget);

    tabController.animateTo(3);
    await tester.pumpAndSettle();
    expect(find.text('Dooro heerka su’aalaha:'), findsOneWidget);
  });

  testWidgets('Allah name cards have a clear consistent vertical gap',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: IslamicKnowledgePage()),
    );
    await tester.pumpAndSettle();
    final firstCard = find.ancestor(
      of: find.text('Allah'),
      matching: find.byType(AppCard),
    );
    final secondCard = find.ancestor(
      of: find.text('‘Alim al-ghayb wa ash-shahadah'),
      matching: find.byType(AppCard),
    );
    final gap =
        tester.getRect(secondCard).top - tester.getRect(firstCard).bottom;
    expect(gap, 14);
  });

  testWidgets('reading lists remain scrollable and clear on phone and tablet',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [const Size(320, 640), const Size(800, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        const MaterialApp(home: IslamicKnowledgePage()),
      );
      await tester.pumpAndSettle();
      DefaultTabController.of(
        tester.element(find.byType(TabBar).first),
      ).animateTo(1);
      await tester.pumpAndSettle();

      final firstItem = find.text('Aadam عليه السلام');
      await tester.ensureVisible(firstItem);
      await tester.pumpAndSettle();
      expect(tester.getRect(firstItem).top, greaterThanOrEqualTo(0));

      final lastItem = find.text('Muxammad ﷺ');
      for (var attempt = 0;
          attempt < 6 && lastItem.evaluate().isEmpty;
          attempt++) {
        await tester.drag(
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
      }
      expect(lastItem, findsOneWidget);
      await tester.ensureVisible(lastItem);
      await tester.pumpAndSettle();
      expect(tester.getRect(lastItem).bottom, lessThanOrEqualTo(size.height));
      expect(tester.takeException(), isNull);
    }
  });
}
