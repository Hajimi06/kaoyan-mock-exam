import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/data/paper_archive_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/models/paper_review.dart';
import 'package:mock_exam/src/ui/paper_archive_screen.dart';
import 'package:mock_exam/src/ui/generated_screen.dart';
import 'package:mock_exam/src/ui/providers.dart';

void main() {
  testWidgets('deleting a generated paper requires one confirmation', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);
    final examId = await repo.createExam('备考配置');
    await repo.insertPaper(
      PaperData(examId: examId, title: '待删除试卷', status: 'done'),
    );
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    container.read(currentExamProvider.notifier).setExam(examId);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GeneratedScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('删除试卷'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('待删除试卷'), findsOneWidget);
    await tester.tap(find.byTooltip('删除试卷'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认删除'));
    await tester.pumpAndSettle();
    expect(find.text('还没有模拟试卷'), findsOneWidget);
    expect(await repo.getPapers(examId), isEmpty);
  });

  test(
    'exam archives keep independent scores and original question details',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftGenerationRepository(db);
      final archives = PaperArchiveRepository(db);
      final examId = await repo.createExam('科目 A');
      final otherExam = await repo.createExam('科目 B');
      final moduleId = await db
          .into(db.modules)
          .insert(
            ModulesCompanion.insert(examId: examId, name: '模块', orderIndex: 1),
          );
      final questionId = await repo.insertQuestion(
        QuestionData(
          moduleId: moduleId,
          stem: '原题',
          type: kQuestionTypeAnswer,
          options: [],
          answerIndex: -1,
          answerJson: '["参考答案"]',
          explanation: '原解析',
          source: 'generated',
          difficulty: 'medium',
        ),
      );
      final paperId = await repo.insertPaper(
        PaperData(examId: examId, title: '测试卷', status: 'done'),
      );
      await repo.insertPaperQuestion(paperId, questionId, 0, points: 12);
      Future<void> save(int value, {PaperMode mode = PaperMode.exam}) async {
        final q = (await repo.getPaperQuestions(paperId)).single;
        await archives.save(
          paperId: paperId,
          title: '测试卷',
          mode: mode,
          questions: [
            ReviewedPaperQuestion(
              q,
              const PaperResponse(written: '我的答案'),
              value,
            ),
          ],
        );
      }

      await expectLater(save(1201), throwsArgumentError);
      expect(await archives.list(examId), isEmpty);
      expect(await db.select(db.attempts).get(), isEmpty);
      await save(850);
      await repo.updateAnswerPoints(paperId, {questionId: 14});
      await save(1400);
      final entries = await archives.list(examId);
      expect(entries.map((item) => item.score), [1400, 850]);
      final archived = (await archives.read(examId, entries.last.id)).single;
      expect(archived.question.points, 12);
      expect(archived.question.explanation, '原解析');
      expect(archived.response.written, '我的答案');
      expect(await archives.list(otherExam), isEmpty);
      await archives.delete(otherExam, entries.last.id);
      expect(await archives.list(examId), hasLength(2));
      await archives.delete(examId, entries.last.id);
      expect((await archives.list(examId)).single.score, 1400);
      expect(await db.select(db.attempts).get(), hasLength(2));

      await db.customStatement(
        "CREATE TRIGGER block_attempt BEFORE INSERT ON attempts "
        "BEGIN SELECT RAISE(ABORT, 'test save failure'); END",
      );
      await expectLater(save(800, mode: PaperMode.drill), throwsA(anything));
      expect(await archives.list(examId), hasLength(1));
      await db.customStatement('DROP TRIGGER block_attempt');
      await save(800, mode: PaperMode.drill);
      expect((await archives.list(examId)).first.mode, PaperMode.drill);
      expect(await db.select(db.attempts).get(), hasLength(3));
      await expectLater(repo.deletePaper(otherExam, paperId), throwsStateError);
      await repo.deletePaper(examId, paperId);
      expect(await repo.getPapers(examId), isEmpty);
      expect(await repo.getPaperQuestions(paperId), isEmpty);
      expect((await repo.getAllQuestions(examId)).single.id, questionId);
      expect(await archives.list(examId), hasLength(2));
      final attempts = await db.select(db.attempts).get();
      expect(attempts, hasLength(3));
      expect(attempts.map((attempt) => attempt.paperId), everyElement(isNull));
    },
  );

  testWidgets(
    'archive can be reopened and deletion requires one confirmation',
    (tester) async {
      final archive = _ArchiveList();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [paperArchiveProvider.overrideWithValue(archive)],
          child: const MaterialApp(home: PaperArchiveScreen(examId: 1)),
        ),
      );
      await tester.pumpAndSettle();
      for (var visit = 0; visit < 2; visit++) {
        await tester.tap(find.text('测试卷'));
        await tester.pumpAndSettle();
        expect(find.text('得分 8.5 / 12 分'), findsOneWidget);
        await tester.tap(find.text('第 1 题 · 解答'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('评分解析'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('评分解析'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('删除批阅档案'));
      await tester.pumpAndSettle();
      expect(find.text('删除批阅档案？'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(archive.deleted, 0);
      await tester.tap(find.byTooltip('删除批阅档案'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('删除档案'));
      await tester.pumpAndSettle();
      expect(archive.deleted, 1);
      expect(find.text('还没有批阅档案'), findsOneWidget);
    },
  );
}

class _ArchiveList implements PaperArchiveRepository {
  int deleted = 0;

  @override
  Future<List<PaperArchiveSummary>> list(int examId) async => [
    if (deleted == 0)
      PaperArchiveSummary(
        id: 1,
        title: '测试卷',
        mode: PaperMode.exam,
        createdAt: DateTime(2026, 12, 8),
        score: 850,
        maxPoints: 12,
      ),
  ];

  @override
  Future<void> delete(int examId, int id) async => deleted++;

  @override
  Future<List<ReviewedPaperQuestion>> read(int examId, int id) async => [
    ReviewedPaperQuestion(
      QuestionData(
        moduleId: 1,
        stem: '解答题题干',
        options: [],
        type: kQuestionTypeAnswer,
        answerIndex: -1,
        answerJson: '["参考作答"]',
        explanation: '评分解析',
        source: 'generated',
        difficulty: 'medium',
        paperPoints: 12,
      ),
      const PaperResponse(written: '我的答案'),
      850,
    ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
