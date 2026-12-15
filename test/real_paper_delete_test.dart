import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/services/question_json.dart';
import 'package:mock_exam/src/ui/providers.dart';
import 'package:mock_exam/src/ui/question_bank_screen.dart';

void main() {
  testWidgets(
    'delete only the confirmed real paper and keep other years and exams',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftGenerationRepository(db);
      final exam = await repo.createExam('408');
      final other = await repo.createExam('other');
      Future<int> add(int id, int year, int number) => repo.insertQuestion(
        parseQuestionsJson(
          '{"questions":[{"type":"单选","stem":"题$number","options":["甲","乙"],"answer":0,"examCode":"408","year":$year,"questionNumber":$number}]}',
          -id,
        ).single,
      );
      final first = await add(exam, 2024, 1);
      await add(exam, 2024, 2);
      await add(exam, 2023, 1);
      final second = await add(other, 2024, 1);
      await expectLater(
        repo.deleteRealQuestions(exam, [first, second]),
        throwsStateError,
      );
      expect(await repo.getAllQuestions(exam), hasLength(3));
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      container.read(currentExamProvider.notifier).setExam(exam);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: QuestionBankScreen()),
        ),
      );
      await tester.pumpAndSettle();
      double top(int year) =>
          tester.getTopLeft(find.text('$year 年 · 408 · 真题')).dy;
      expect(top(2024), lessThan(top(2023)));
      await tester.tap(find.text('年份正序'));
      await tester.pumpAndSettle();
      expect(top(2023), lessThan(top(2024)));
      await tester.tap(find.text('年份倒序'));
      await tester.pumpAndSettle();
      expect(top(2024), lessThan(top(2023)));
      final button = find.text('删除整套').first;
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.textContaining('全部 2 道真题'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(await repo.getAllQuestions(exam), hasLength(3));
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.text('确认删除'));
      await tester.pumpAndSettle();
      expect(find.text('2024 年 · 408 · 真题'), findsNothing);
      expect(find.text('2023 年 · 408 · 真题'), findsOneWidget);
      expect(await repo.getAllQuestions(exam), hasLength(1));
      expect(await repo.getAllQuestions(other), hasLength(1));
      expect(
        await db.customSelect('SELECT * FROM question_exam_sources').get(),
        hasLength(2),
      );
    },
  );
}
