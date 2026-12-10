import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/data/generation_repository.dart';
import 'package:mock_exam/src/models/models.dart';
import 'package:mock_exam/src/ui/paper_points_screen.dart';

void main() {
  testWidgets('editor stays open until the new points are saved', (
    tester,
  ) async {
    final pending = Completer<void>();
    Map<int, int>? saved;
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => PaperPointsScreen(
                    title: '试卷 A',
                    questions: [
                      QuestionData(
                        id: 1,
                        moduleId: 1,
                        type: kQuestionTypeAnswer,
                        stem: '解答一',
                        options: [],
                        answerIndex: -1,
                        explanation: '',
                        source: 'generated',
                        difficulty: 'medium',
                      ),
                    ],
                    onSave: (points) {
                      saved = points;
                      return pending.future;
                    },
                  ),
                ),
              );
            },
            child: const Text('编辑'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '12');
    await tester.pump();
    await tester.tap(find.text('保存分值'));
    await tester.pump();
    expect(saved, {1: 12});
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('设置解答题分值'), findsOneWidget);
    pending.complete();
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.text('编辑'), findsOneWidget);
  });

  test('each answer question keeps its own points within its paper', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftGenerationRepository(db);
    final examId = await repo.createExam('测试课程');
    final moduleId = await db
        .into(db.modules)
        .insert(
          ModulesCompanion.insert(examId: examId, name: '科目', orderIndex: 1),
        );
    final questions = [
      for (final stem in ['解答一', '解答二'])
        await repo.insertQuestion(
          QuestionData(
            moduleId: moduleId,
            type: kQuestionTypeAnswer,
            stem: stem,
            options: [],
            answerIndex: -1,
            answerJson: '["参考答案"]',
            explanation: '',
            source: 'generated',
            difficulty: 'medium',
          ),
        ),
    ];
    final paperId = await repo.insertPaper(
      PaperData(examId: examId, title: '试卷 A', status: 'done'),
    );
    final otherPaperId = await repo.insertPaper(
      PaperData(examId: examId, title: '试卷 B', status: 'done'),
    );
    for (final (index, questionId) in questions.indexed) {
      await repo.insertPaperQuestion(paperId, questionId, index, points: 8);
    }
    await repo.insertPaperQuestion(otherPaperId, questions.first, 0);

    await repo.updateAnswerPoints(paperId, {
      questions.first: 12,
      questions.last: 9,
    });
    expect((await repo.getPaperQuestions(paperId)).map((q) => q.points), [
      12,
      9,
    ]);
    expect((await repo.getPaperQuestions(otherPaperId)).single.points, 10);

    await expectLater(
      repo.updateAnswerPoints(paperId, {questions.first: 7, questions.last: 0}),
      throwsArgumentError,
    );
    expect((await repo.getPaperQuestions(paperId)).map((q) => q.points), [
      12,
      9,
    ]);
  });
}
