import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/design_system/design_system.dart';
import 'package:mock_exam/src/ui/practice_screen.dart';
import 'package:mock_exam/src/ui/providers.dart';

class PendingRepo implements GenerationRepository {
  final done = Completer<void>();
  int calls = 0;
  final answers = <int>[];
  @override
  Future<List<QuestionData>> getPaperQuestions(int id) async => [
    QuestionData(
      id: 1,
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

void main() {
  testWidgets('pending save freezes answer and prevents duplicate attempts', (
    tester,
  ) async {
    final repo = PendingRepo();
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
    final repo = TypedRepo('多选');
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
    await tester.enterText(find.byType(TextField), '我的答案');
    await tester.pump();
    await tester.tap(find.text('查看参考答案'));
    await tester.pumpAndSettle();
    expect(repo.saved, isNull);
    await tester.scrollUntilVisible(find.text('自评：答对'), 180, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('自评：答对'));
    await tester.pumpAndSettle();
    expect(repo.saved!.userAnswerJson, '["我的答案"]');
    expect(repo.saved!.gradingMethod, 'self');
    expect(repo.saved!.isCorrect, true);
  });
}

class TypedRepo implements GenerationRepository {
  final String type;
  TypedRepo(this.type);
  AttemptData? saved;
  @override
  Future<List<QuestionData>> getPaperQuestions(int id) async => [
    QuestionData(
      id: 1,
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
