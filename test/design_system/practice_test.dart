import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/data/paper_archive_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/models/paper_review.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/ui/practice_screen.dart';
import 'package:mock_exam/src/ui/providers.dart';

class PendingRepo implements GenerationRepository {
  final bool more;
  PendingRepo({this.more = false});
  final done = Completer<void>();
  int calls = 0;
  final answers = <int>[];
  @override
  Future<List<QuestionData>> getPaperQuestions(int id) async => [
    for (final questionId in [1, if (more) 2])
      QuestionData(
        id: questionId,
        moduleId: 1,
        stem: '测试题',
        options: ['选项甲', '选项乙', '选项丙', '选项丁'],
        answerIndex: 0,
        explanation: '解析',
        source: 'generated',
        difficulty: 'medium',
      ),
  ];
  @override
  Future<void> insertAttempt(AttemptData attempt) async {
    calls++;
    answers.add(attempt.userAnswer);
    await done.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class RecordingArchive implements PaperArchiveRepository {
  List<ReviewedPaperQuestion>? saved;
  PaperMode? recordedMode;

  @override
  Future<void> save({
    required int paperId,
    required String title,
    required PaperMode mode,
    required List<ReviewedPaperQuestion> questions,
  }) async {
    recordedMode = mode;
    saved = questions;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> switchToDrill(WidgetTester tester) async {
  await tester.tap(find.text('套卷模式'));
  await tester.pumpAndSettle();
  await tester.tap(
    find.widgetWithText(CheckedPopupMenuItem<PaperMode>, '刷题模式'),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('paper is the default and answers stay hidden until submission', (
    tester,
  ) async {
    final repo = PendingRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repoProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const PracticeScreen(paperId: 1, title: '测试卷'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('套卷模式'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '提交整卷'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('选项甲'));
    await tester.pump();
    expect(find.text('参考答案'), findsNothing);
    expect(repo.calls, 0);
    await tester.tap(find.text('提交整卷'));
    await tester.pumpAndSettle();
    expect(find.text('整卷批阅'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('参考答案'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('参考答案'), findsOneWidget);
    expect(repo.calls, 0);
  });

  testWidgets(
    'exam requires every answer and a valid manual score before archiving',
    (tester) async {
      final repo = MixedPaperRepo();
      final archive = RecordingArchive();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            repoProvider.overrideWithValue(repo),
            paperArchiveProvider.overrideWithValue(archive),
          ],
          child: MaterialApp(
            theme: StudyTheme.light,
            home: const PracticeScreen(paperId: 1, title: '测试卷'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('下一题'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '我的作答');
      await tester.pump();
      FilledButton action(String label) =>
          tester.widget(find.widgetWithText(FilledButton, label));
      expect(action('提交整卷').onPressed, isNull);
      await tester.tap(find.text('上一题'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('选项甲'));
      await tester.tap(find.text('下一题'));
      await tester.pumpAndSettle();
      expect(find.text('我的作答'), findsWidgets);
      expect(find.text('参考答案'), findsNothing);
      await tester.tap(find.text('提交整卷'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('回答正确'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('回答正确'), findsOneWidget);
      await tester.tap(find.text('下一题'));
      await tester.pumpAndSettle();
      final field = find.byType(TextFormField);
      await tester.scrollUntilVisible(
        field,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      for (final invalid in ['-1', '2.01']) {
        await tester.enterText(field, invalid);
        await tester.pump();
        expect(action('完成批阅').onPressed, isNull);
      }
      await tester.enterText(field, '0');
      await tester.pump();
      expect(action('完成批阅').onPressed, isNotNull);
      await tester.enterText(field, '1.25');
      await tester.pump();
      await tester.tap(find.text('完成批阅'));
      await tester.pumpAndSettle();
      expect(archive.recordedMode, PaperMode.exam);
      expect(archive.saved!.map((item) => item.score), [200, 125]);
      expect(archive.saved!.last.response.written, '我的作答');
      expect(repo.calls, 0);
      expect(find.text('得分 3.25 / 4 分'), findsOneWidget);
    },
  );

  testWidgets('pending save freezes answer and prevents duplicate attempts', (
    tester,
  ) async {
    final repo = PendingRepo(more: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repoProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const PracticeScreen(paperId: 1, title: '练习'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await switchToDrill(tester);
    await tester.tap(find.text('选项甲'));
    await tester.pump();
    await tester.tap(find.text('提交答案'));
    await tester.pump();
    await tester.tap(find.text('选项乙'));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(repo.calls, 1);
    repo.done.complete();
    await tester.pumpAndSettle();
    expect(repo.answers, [0]);
    await tester.scrollUntilVisible(find.text('回答正确'), 150);
    expect(find.text('回答正确'), findsOneWidget);
  });

  testWidgets('multiple-choice saves all selected answers and grades exactly', (
    tester,
  ) async {
    final repo = TypedRepo('多选', more: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repoProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const PracticeScreen(paperId: 1, title: '练习'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await switchToDrill(tester);
    await tester.tap(find.text('选项甲'));
    await tester.tap(find.text('选项丙'));
    await tester.pump();
    await tester.tap(find.text('提交答案'));
    await tester.pumpAndSettle();
    expect(repo.saved!.isCorrect, true);
    expect(repo.saved!.userAnswerJson, '[0,2]');
  });
  testWidgets('written answer is saved only after explicit self grading', (
    tester,
  ) async {
    final repo = TypedRepo('解答');
    final archive = RecordingArchive();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repoProvider.overrideWithValue(repo),
          paperArchiveProvider.overrideWithValue(archive),
        ],
        child: MaterialApp(
          theme: StudyTheme.light,
          home: const PracticeScreen(paperId: 1, title: '练习'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await switchToDrill(tester);
    expect(find.text('10 分'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '我的答案');
    await tester.pump();
    await tester.tap(find.text('查看参考答案'));
    await tester.pumpAndSettle();
    expect(repo.saved, isNull);
    await tester.scrollUntilVisible(
      find.byType(TextFormField),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextFormField), '7.5');
    await tester.pump();
    await tester.tap(find.text('确认得分'));
    await tester.pumpAndSettle();
    expect(repo.saved, isNull);
    final attempt = archive.saved!.single.attempt(1);
    expect(attempt.userAnswerJson, '["我的答案"]');
    await tester.tap(find.text('查看结果'));
    await tester.pumpAndSettle();
    expect(find.text('得分 7.5 / 10 分'), findsOneWidget);
    expect(attempt.gradingMethod, 'self');
    expect(attempt.isCorrect, false);
    expect(archive.saved!.single.score, 750);
    expect(archive.recordedMode, PaperMode.drill);
  });
}

class MixedPaperRepo extends PendingRepo {
  @override
  Future<List<QuestionData>> getPaperQuestions(int id) async => [
    ...await super.getPaperQuestions(id),
    ...(await TypedRepo(kQuestionTypeBlank).getPaperQuestions(id)),
  ];
}

class TypedRepo implements GenerationRepository {
  final String type;
  final bool more;
  TypedRepo(this.type, {this.more = false});
  AttemptData? saved;
  @override
  Future<List<QuestionData>> getPaperQuestions(int id) async => [
    for (final questionId in [1, if (more) 2])
      QuestionData(
        id: questionId,
        moduleId: 1,
        stem: '测试题',
        options: type == '多选' ? ['选项甲', '选项乙', '选项丙', '选项丁'] : [],
        answerIndex: -1,
        type: type,
        answerJson: type == '多选' ? '[0,2]' : '["参考答案"]',
        explanation: '解析',
        source: 'generated',
        difficulty: 'medium',
      ),
  ];
  @override
  Future<void> insertAttempt(AttemptData attempt) async {
    saved = attempt;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
